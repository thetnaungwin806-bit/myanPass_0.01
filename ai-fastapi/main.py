"""MyanPass FastAPI Backend (SQLite + Graph Traversal + Local LLM Adapter).

Startup command:
  cd ai-fastapi
  pip install -r requirements.txt
  uvicorn main:app --reload --host 0.0.0.0 --port 8000
"""

from __future__ import annotations

import json
from contextlib import asynccontextmanager
from datetime import datetime
from typing import Any

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from database import (
    find_person_by_nrc_or_household,
    get_connection,
    list_cases_from_db,
    run_cross_check,
    traverse_person_graph,
)
from llm_adapter import OllamaAdapter
from seed_data import seed_database


@asynccontextmanager
async def lifespan(_: FastAPI):
    seed_database(force=False)
    yield


app = FastAPI(
    title="MyanPass AI Verification API",
    version="0.1.0",
    description="Synthetic demo backend for MyanPass (AI Innovation Challenge 2027).",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

llm_adapter = OllamaAdapter()


class NlHierarchyRequest(BaseModel):
    prompt: str = Field(..., min_length=1)


class CrossCheckRequest(BaseModel):
    nrc: str | None = None
    household_serial: str | None = None
    degree: int = Field(default=1, ge=1, le=3)


class DecisionRequest(BaseModel):
    status: str  # "verified" | "flagged" | "pending"
    note: str | None = None


class CreateRecordRequest(BaseModel):
    applicant_name_mm: str
    applicant_name_en: str
    father_name_mm: str
    nrc: str
    dob: str
    township: str
    document_type: str = "nrc"  # "nrc" | "householdList" | "passport"
    household_serial: str | None = None
    profession: str = "Unspecified"
    current_city: str = ""
    origin_city: str = ""


@app.get("/health")
def health() -> dict[str, Any]:
    return {"status": "ok", "service": "myanpass-ai-fastapi", "demoOnly": True}


@app.get("/api/households")
def get_households() -> list[dict[str, Any]]:
    with get_connection() as conn:
        rows = conn.execute(
            "SELECT * FROM households ORDER BY id ASC"
        ).fetchall()
        households = []
        for h in rows:
            members = conn.execute(
                "SELECT id, name_mm, name_en, nrc, profession, current_city, origin_city, dob FROM persons WHERE household_id = ?",
                (h["id"],),
            ).fetchall()
            households.append(
                {
                    "id": h["id"],
                    "serial_number": h["serial_number"],
                    "township": h["township"],
                    "city": h["city"],
                    "region": h["region"],
                    "is_demo_fixture": bool(h["is_demo_fixture"]),
                    "members": [dict(m) for m in members],
                }
            )
        return households


@app.get("/api/cases")
def get_cases() -> list[dict[str, Any]]:
    with get_connection() as conn:
        return list_cases_from_db(conn)


@app.post("/api/records")
def create_record(payload: CreateRecordRequest) -> dict[str, Any]:
    if payload.document_type not in ("nrc", "householdList", "passport"):
        raise HTTPException(status_code=400, detail="Invalid document_type.")

    with get_connection() as conn:
        hh_serial = (
            payload.household_serial.strip()
            if payload.household_serial and payload.household_serial.strip()
            else f"HH-DEMO-{datetime.now().strftime('%H%M%S')}"
        )
        hh_row = conn.execute(
            "SELECT id FROM households WHERE LOWER(serial_number) = LOWER(?)",
            (hh_serial,),
        ).fetchone()
        if hh_row:
            hh_id = int(hh_row["id"])
        else:
            cur_hh = conn.execute(
                """
                INSERT INTO households (serial_number, township, city, region, is_demo_fixture, created_at)
                VALUES (?, ?, ?, ?, 1, ?)
                """,
                (
                    hh_serial,
                    payload.township.strip(),
                    payload.current_city.strip() or payload.township.strip(),
                    payload.township.strip(),
                    datetime.now().isoformat(timespec="seconds"),
                ),
            )
            hh_id = int(cur_hh.lastrowid)

        dup = conn.execute(
            "SELECT id, name_en, township FROM persons WHERE LOWER(nrc) = LOWER(?)",
            (payload.nrc.strip(),),
        ).fetchone()

        cur_p = conn.execute(
            """
            INSERT INTO persons (
                household_id, name_mm, name_en, father_name_mm, father_name_en,
                nrc, dob, profession, education, current_city, origin_city,
                township, is_household_head, is_demo_fixture
            ) VALUES (?, ?, ?, ?, '', ?, ?, ?, 'Unspecified', ?, ?, ?, 1, 1)
            """,
            (
                hh_id,
                payload.applicant_name_mm.strip(),
                payload.applicant_name_en.strip(),
                payload.father_name_mm.strip(),
                payload.nrc.strip(),
                payload.dob.strip(),
                payload.profession.strip() or "Unspecified",
                payload.current_city.strip() or payload.township.strip(),
                payload.origin_city.strip() or payload.township.strip(),
                payload.township.strip(),
            ),
        )
        person_id = int(cur_p.lastrowid)

        conn.execute(
            """
            INSERT INTO documents (
                person_id, household_id, doc_type, serial_or_number,
                extracted_name_mm, extracted_name_en, extracted_father_mm,
                extracted_dob, extracted_city, confidence, is_mismatch, mismatch_note
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0.96, ?, ?)
            """,
            (
                person_id,
                hh_id,
                payload.document_type,
                payload.nrc.strip(),
                payload.applicant_name_mm.strip(),
                payload.applicant_name_en.strip(),
                payload.father_name_mm.strip(),
                payload.dob.strip(),
                payload.current_city.strip() or payload.township.strip(),
                1 if dup else 0,
                f"Duplicate NRC matches {dup['name_en']} ({dup['township']})."
                if dup
                else None,
            ),
        )

        case_count = conn.execute("SELECT COUNT(*) FROM cases").fetchone()[0]
        case_id = f"MP-DEMO-2027-{case_count + 1:03d}"
        status = "flagged" if dup else "pending"
        ai_summary = (
            f"AI Consistency Check flagged duplicate NRC ({payload.nrc.strip()}) matching {dup['name_en']}."
            if dup
            else f"New {payload.document_type} record saved to SQLite and queued for officer review."
        )

        extracted_fields = [
            {
                "label": "NRC Number",
                "value": payload.nrc.strip(),
                "confidence": 0.96,
                "isMismatch": bool(dup),
                "mismatchNote": (
                    f"Duplicate NRC matches {dup['name_en']} ({dup['township']})."
                    if dup
                    else None
                ),
            },
            {
                "label": "Profession",
                "value": payload.profession.strip() or "Unspecified",
                "confidence": 0.94,
                "isMismatch": False,
                "mismatchNote": None,
            },
            {
                "label": "Current / Origin City",
                "value": f"{payload.current_city.strip() or payload.township.strip()} / {payload.origin_city.strip() or payload.township.strip()}",
                "confidence": 0.94,
                "isMismatch": False,
                "mismatchNote": None,
            },
            {
                "label": "Household Serial",
                "value": hh_serial,
                "confidence": 0.95,
                "isMismatch": False,
                "mismatchNote": None,
            },
        ]
        family_members = [
            {
                "id": f"FM-{person_id}",
                "nameMm": payload.father_name_mm.strip(),
                "nameEn": "Father (Digitized Entry)",
                "nrc": "Pending Link",
                "relationship": "Father",
            }
        ]
        submitted_date = datetime.now().isoformat(timespec="seconds")

        conn.execute(
            """
            INSERT INTO cases (
                case_id, person_id, household_id, applicant_name_mm,
                applicant_name_en, document_type, status, submitted_date,
                extracted_fields_json, family_members_json, ai_summary,
                is_demo_fixture
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
            """,
            (
                case_id,
                person_id,
                hh_id,
                payload.applicant_name_mm.strip(),
                payload.applicant_name_en.strip(),
                payload.document_type,
                status,
                submitted_date,
                json.dumps(extracted_fields, ensure_ascii=False),
                json.dumps(family_members, ensure_ascii=False),
                ai_summary,
            ),
        )

        return {
            "caseId": case_id,
            "applicantNameMm": payload.applicant_name_mm.strip(),
            "applicantNameEn": payload.applicant_name_en.strip(),
            "documentType": payload.document_type,
            "status": status,
            "submittedDate": submitted_date,
            "extractedFields": extracted_fields,
            "familyMembers": family_members,
            "aiSummary": ai_summary,
            "isDemoFixture": True,
        }


def _dimension_badge(person: dict[str, Any], dimension: str) -> str:
    if dimension == "profession":
        return f"{person['profession']} • {person['education']}"
    if dimension == "city":
        curr = person["current_city"] or person["township"]
        orig = person["origin_city"] or curr
        return f"Lives: {curr} • Origin: {orig}"
    if dimension == "education":
        return str(person["education"])
    if dimension == "township":
        return str(person["township"])
    if dimension == "dob_year":
        return f"Born {str(person['dob'])[:4]}"
    return str(person["nrc"])


@app.post("/api/ai/nl-hierarchy")
async def nl_hierarchy(payload: NlHierarchyRequest) -> dict[str, Any]:
    parsed = await llm_adapter.parse_prompt(payload.prompt)

    with get_connection() as conn:
        root = find_person_by_nrc_or_household(
            conn,
            nrc=parsed.nrc,
            household_serial=parsed.household_serial,
        )
        # Default to primary showcase household HH-DEMO-1001 if prompt asks
        # generically about "this household" without specifying an NRC/serial.
        if root is None and not parsed.nrc and not parsed.household_serial:
            root = find_person_by_nrc_or_household(
                conn,
                household_serial="HH-DEMO-1001",
            )

        if root is None:
            return {
                "found": False,
                "dimension": parsed.dimension,
                "degree": parsed.degree,
                "title": "No Matching Household Found",
                "summary": (
                    f"Could not locate NRC '{parsed.nrc}' or Household "
                    f"'{parsed.household_serial}' in the demo SQLite database."
                ),
                "nodes": [],
                "edges": [],
            }

        nodes_map, edges = traverse_person_graph(
            conn,
            int(root["id"]),
            max_degree=parsed.degree,
        )

        nodes = []
        for pid, p in nodes_map.items():
            nodes.append(
                {
                    "id": str(pid),
                    "name_mm": p["name_mm"],
                    "name_en": p["name_en"],
                    "nrc": p["nrc"],
                    "degree": p["degree"],
                    "profession": p["profession"],
                    "current_city": p["current_city"],
                    "origin_city": p["origin_city"],
                    "education": p["education"],
                    "dob": p["dob"],
                    "badge": _dimension_badge(p, parsed.dimension),
                    "is_root": pid == int(root["id"]),
                }
            )

        dim_titles = {
            "family": "Family Relation Hierarchy",
            "profession": "Profession & Occupation Hierarchy",
            "city": "City & Origin Residence Hierarchy",
            "education": "Education Hierarchy",
            "township": "Township Grouping Hierarchy",
            "dob_year": "Birth Year Lineage Hierarchy",
        }
        title = dim_titles.get(parsed.dimension, "Dynamic Household Hierarchy")
        summary = (
            f"Generated {parsed.degree}-degree {title.lower()} for "
            f"{root['name_en']} ({root['nrc']}) with {len(nodes)} connected nodes."
        )

        def _specific_relation(raw_rel: str, target_person: dict[str, Any], deg: int) -> str:
            name_mm = str(target_person.get("name_mm", ""))
            is_female = name_mm.startswith(("ဒေါ်", "မ", "နန်း")) and not name_mm.startswith("မောင်")
            if raw_rel == "parent":
                if deg >= 2:
                    return "Grandmother" if is_female else "Grandfather"
                return "Mother" if is_female else "Father"
            if raw_rel == "child":
                return "Daughter" if is_female else "Son"
            if raw_rel == "spouse":
                return "Spouse"
            if raw_rel == "sibling":
                return "Sister" if is_female else "Brother"
            return raw_rel.title()

        specific_edges = []
        for e in edges:
            target = nodes_map.get(int(e["to_id"]), {})
            specific_edges.append(
                {
                    **e,
                    "relation_type": _specific_relation(
                        str(e["relation_type"]),
                        target,
                        int(e["degree"]),
                    ),
                }
            )

        return {
            "found": True,
            "dimension": parsed.dimension,
            "degree": parsed.degree,
            "title": title,
            "summary": summary,
            "nodes": nodes,
            "edges": specific_edges,
        }


@app.post("/api/ai/cross-check")
def cross_check(payload: CrossCheckRequest) -> dict[str, Any]:
    with get_connection() as conn:
        return run_cross_check(
            conn,
            nrc=payload.nrc,
            household_serial=payload.household_serial,
            degree=payload.degree,
        )


@app.post("/api/cases/{case_id}/decision")
def decide_case(case_id: str, payload: DecisionRequest) -> dict[str, Any]:
    if payload.status not in ("verified", "flagged", "pending"):
        raise HTTPException(status_code=400, detail="Invalid case status.")

    with get_connection() as conn:
        row = conn.execute(
            "SELECT * FROM cases WHERE case_id = ?",
            (case_id,),
        ).fetchone()
        if row is None:
            raise HTTPException(status_code=404, detail=f"Case not found: {case_id}")

        updated_summary = row["ai_summary"]
        if payload.note and payload.note.strip():
            updated_summary = f"{updated_summary}\nOfficer note: {payload.note.strip()}"

        conn.execute(
            "UPDATE cases SET status = ?, ai_summary = ? WHERE case_id = ?",
            (payload.status, updated_summary, case_id),
        )
        updated = conn.execute(
            "SELECT * FROM cases WHERE case_id = ?",
            (case_id,),
        ).fetchone()
        return {
            "caseId": updated["case_id"],
            "applicantNameMm": updated["applicant_name_mm"],
            "applicantNameEn": updated["applicant_name_en"],
            "documentType": updated["document_type"],
            "status": updated["status"],
            "submittedDate": updated["submitted_date"],
            "extractedFields": json.loads(updated["extracted_fields_json"]),
            "familyMembers": json.loads(updated["family_members_json"]),
            "aiSummary": updated["ai_summary"],
            "isDemoFixture": bool(updated["is_demo_fixture"]),
        }

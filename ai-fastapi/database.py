"""SQLite database schema, graph traversal, and cross-document verification."""

from __future__ import annotations

import json
import sqlite3
from collections import deque
from datetime import datetime
from pathlib import Path
from typing import Any

DB_PATH = Path(__file__).resolve().parent / "myanpass_demo.db"


def get_connection(db_path: Path = DB_PATH) -> sqlite3.Connection:
    conn = sqlite3.connect(str(db_path), check_same_thread=False)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn


def init_db(db_path: Path = DB_PATH) -> None:
    with get_connection(db_path) as conn:
        conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS households (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                serial_number TEXT UNIQUE NOT NULL,
                township TEXT NOT NULL,
                city TEXT NOT NULL,
                region TEXT NOT NULL,
                is_demo_fixture INTEGER NOT NULL DEFAULT 1,
                created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS persons (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                household_id INTEGER REFERENCES households(id) ON DELETE SET NULL,
                name_mm TEXT NOT NULL,
                name_en TEXT NOT NULL,
                father_name_mm TEXT NOT NULL,
                father_name_en TEXT NOT NULL DEFAULT '',
                nrc TEXT NOT NULL,
                dob TEXT NOT NULL,
                profession TEXT NOT NULL DEFAULT 'Unspecified',
                education TEXT NOT NULL DEFAULT 'Unspecified',
                current_city TEXT NOT NULL DEFAULT '',
                origin_city TEXT NOT NULL DEFAULT '',
                township TEXT NOT NULL DEFAULT '',
                is_household_head INTEGER NOT NULL DEFAULT 0,
                is_demo_fixture INTEGER NOT NULL DEFAULT 1
            );

            CREATE TABLE IF NOT EXISTS relationships (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                from_person_id INTEGER NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
                to_person_id INTEGER NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
                relation_type TEXT NOT NULL CHECK (
                    relation_type IN ('parent', 'child', 'spouse', 'sibling')
                ),
                UNIQUE(from_person_id, to_person_id, relation_type)
            );

            CREATE TABLE IF NOT EXISTS documents (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                person_id INTEGER NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
                household_id INTEGER REFERENCES households(id) ON DELETE SET NULL,
                doc_type TEXT NOT NULL CHECK (
                    doc_type IN ('nrc', 'householdList', 'passport')
                ),
                serial_or_number TEXT NOT NULL,
                extracted_name_mm TEXT NOT NULL,
                extracted_name_en TEXT NOT NULL,
                extracted_father_mm TEXT NOT NULL,
                extracted_dob TEXT NOT NULL,
                extracted_city TEXT NOT NULL DEFAULT '',
                confidence REAL NOT NULL DEFAULT 0.95,
                is_mismatch INTEGER NOT NULL DEFAULT 0,
                mismatch_note TEXT
            );

            CREATE TABLE IF NOT EXISTS cases (
                case_id TEXT PRIMARY KEY,
                person_id INTEGER REFERENCES persons(id) ON DELETE SET NULL,
                household_id INTEGER REFERENCES households(id) ON DELETE SET NULL,
                applicant_name_mm TEXT NOT NULL,
                applicant_name_en TEXT NOT NULL,
                document_type TEXT NOT NULL CHECK (
                    document_type IN ('nrc', 'householdList', 'passport')
                ),
                status TEXT NOT NULL CHECK (
                    status IN ('verified', 'flagged', 'pending')
                ),
                submitted_date TEXT NOT NULL,
                extracted_fields_json TEXT NOT NULL,
                family_members_json TEXT NOT NULL,
                ai_summary TEXT NOT NULL,
                is_demo_fixture INTEGER NOT NULL DEFAULT 1
            );
            """
        )


def levenshtein_distance(a: str, b: str) -> int:
    """Compute character-level edit distance (supports Burmese Unicode & ASCII)."""
    s1 = a.strip()
    s2 = b.strip()
    if s1 == s2:
        return 0
    if not s1:
        return len(s2)
    if not s2:
        return len(s1)

    prev = list(range(len(s2) + 1))
    for i, c1 in enumerate(s1, start=1):
        curr = [i]
        for j, c2 in enumerate(s2, start=1):
            cost = 0 if c1 == c2 else 1
            curr.append(
                min(
                    curr[j - 1] + 1,
                    prev[j] + 1,
                    prev[j - 1] + cost,
                )
            )
        prev = curr
    return prev[-1]


def find_person_by_nrc_or_household(
    conn: sqlite3.Connection,
    nrc: str | None = None,
    household_serial: str | None = None,
) -> sqlite3.Row | None:
    if nrc:
        row = conn.execute(
            "SELECT * FROM persons WHERE LOWER(nrc) = LOWER(?) LIMIT 1",
            (nrc.strip(),),
        ).fetchone()
        if row:
            return row

    if household_serial:
        row = conn.execute(
            """
            SELECT p.* FROM persons p
            JOIN households h ON p.household_id = h.id
            WHERE LOWER(h.serial_number) = LOWER(?)
            ORDER BY p.is_household_head DESC, p.id ASC
            LIMIT 1
            """,
            (household_serial.strip(),),
        ).fetchone()
        if row:
            return row

    return None


def traverse_person_graph(
    conn: sqlite3.Connection,
    root_person_id: int,
    max_degree: int = 1,
) -> tuple[dict[int, dict[str, Any]], list[dict[str, Any]]]:
    """BFS traversal over `relationships` up to `max_degree` hops."""
    max_degree = max(1, min(max_degree, 3))
    visited_degree: dict[int, int] = {root_person_id: 0}
    nodes: dict[int, dict[str, Any]] = {}
    edges: list[dict[str, Any]] = []
    seen_edges: set[tuple[int, int, str]] = set()

    queue: deque[tuple[int, int]] = deque([(root_person_id, 0)])

    while queue:
        person_id, deg = queue.popleft()
        person_row = conn.execute(
            """
            SELECT p.*, h.serial_number AS household_serial
            FROM persons p
            LEFT JOIN households h ON p.household_id = h.id
            WHERE p.id = ?
            """,
            (person_id,),
        ).fetchone()
        if person_row is None:
            continue

        person_dict = dict(person_row)
        person_dict["degree"] = deg
        nodes[person_id] = person_dict

        if deg >= max_degree:
            continue

        rel_rows = conn.execute(
            """
            SELECT from_person_id, to_person_id, relation_type
            FROM relationships
            WHERE from_person_id = ?
            """,
            (person_id,),
        ).fetchall()

        for rel in rel_rows:
            target_id = int(rel["to_person_id"])
            rel_type = str(rel["relation_type"])
            edge_key = (person_id, target_id, rel_type)
            if edge_key not in seen_edges:
                seen_edges.add(edge_key)
                edges.append(
                    {
                        "from_id": str(person_id),
                        "to_id": str(target_id),
                        "relation_type": rel_type,
                        "degree": deg + 1,
                    }
                )
            if target_id not in visited_degree:
                visited_degree[target_id] = deg + 1
                queue.append((target_id, deg + 1))

    return nodes, edges


def _parse_year(dob: str) -> int | None:
    try:
        return datetime.strptime(dob.strip()[:10], "%Y-%m-%d").year
    except ValueError:
        return None


def run_cross_check(
    conn: sqlite3.Connection,
    nrc: str | None = None,
    household_serial: str | None = None,
    degree: int = 1,
) -> dict[str, Any]:
    """Traverse connected relatives up to `degree` and flag anomalies."""
    root = find_person_by_nrc_or_household(
        conn,
        nrc=nrc,
        household_serial=household_serial,
    )
    if root is None:
        return {
            "found": False,
            "query_nrc": nrc,
            "query_household_serial": household_serial,
            "degree": degree,
            "checked_persons": 0,
            "flags": [],
            "summary": "No matching person or household found in the demo registry.",
        }

    nodes, edges = traverse_person_graph(conn, int(root["id"]), max_degree=degree)
    flags: list[dict[str, Any]] = []
    seen_flags: set[tuple[str, str, str]] = set()

    def add_flag(
        category: str,
        severity: str,
        person_name: str,
        person_nrc: str,
        deg: int,
        title: str,
        detail: str,
    ) -> None:
        key = (category, person_nrc, title)
        if key in seen_flags:
            return
        seen_flags.add(key)
        flags.append(
            {
                "category": category,
                "severity": severity,
                "person_name": person_name,
                "person_nrc": person_nrc,
                "degree": deg,
                "title": title,
                "detail": detail,
            }
        )

    for pid, person in nodes.items():
        p_name = f"{person['name_mm']} ({person['name_en']})"
        p_nrc = str(person["nrc"])
        p_deg = int(person["degree"])

        # 1. Duplicate NRC check across different persons / townships
        dup_rows = conn.execute(
            """
            SELECT id, name_en, township, nrc
            FROM persons
            WHERE LOWER(nrc) = LOWER(?) AND id != ?
            """,
            (p_nrc, pid),
        ).fetchall()
        for dup in dup_rows:
            add_flag(
                category="fraud_anomaly",
                severity="high",
                person_name=p_name,
                person_nrc=p_nrc,
                deg=p_deg,
                title="Duplicate NRC Across Registry",
                detail=(
                    f"NRC {p_nrc} is also registered to {dup['name_en']} "
                    f"in {dup['township']}."
                ),
            )

        # Also check same serial number across different townships (e.g. 000319)
        if ")" in p_nrc:
            serial_tail = p_nrc.split(")")[-1]
            tail_rows = conn.execute(
                """
                SELECT id, name_en, township, nrc
                FROM persons
                WHERE nrc LIKE ? AND LOWER(nrc) != LOWER(?)
                """,
                (f"%){serial_tail}", p_nrc),
            ).fetchall()
            for tr in tail_rows:
                add_flag(
                    category="fraud_anomaly",
                    severity="high",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title="Cross-Township NRC Serial Collision",
                    detail=(
                        f"Serial {serial_tail} collides with {tr['nrc']} "
                        f"({tr['name_en']} in {tr['township']})."
                    ),
                )

        # 2. Cross-document mismatch & fuzzy spelling check
        docs = conn.execute(
            "SELECT * FROM documents WHERE person_id = ?",
            (pid,),
        ).fetchall()
        for doc in docs:
            doc_label = str(doc["doc_type"]).upper()
            # Name spelling check (Burmese & English)
            dist_mm = levenshtein_distance(
                str(person["name_mm"]), str(doc["extracted_name_mm"])
            )
            dist_en = levenshtein_distance(
                str(person["name_en"]).lower(),
                str(doc["extracted_name_en"]).lower(),
            )
            if 0 < dist_mm <= 3 or 0 < dist_en <= 3:
                add_flag(
                    category="spelling_error",
                    severity="medium",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title=f"Spelling Variance on {doc_label}",
                    detail=(
                        f"Registry name '{person['name_mm']}' differs slightly "
                        f"from {doc_label} OCR '{doc['extracted_name_mm']}' "
                        f"(edit distance MM={dist_mm}, EN={dist_en})."
                    ),
                )
            elif dist_mm > 3 or dist_en > 3:
                add_flag(
                    category="mismatch",
                    severity="high",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title=f"Name Mismatch on {doc_label}",
                    detail=(
                        f"Registry '{person['name_mm']}' conflicts with "
                        f"{doc_label} '{doc['extracted_name_mm']}'."
                    ),
                )

            # Father name check
            f_dist = levenshtein_distance(
                str(person["father_name_mm"]), str(doc["extracted_father_mm"])
            )
            if 0 < f_dist <= 3:
                add_flag(
                    category="spelling_error",
                    severity="medium",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title=f"Father Name Spelling Variance on {doc_label}",
                    detail=(
                        f"Father name '{person['father_name_mm']}' vs "
                        f"{doc_label} '{doc['extracted_father_mm']}' "
                        f"(edit distance={f_dist})."
                    ),
                )
            elif f_dist > 3:
                add_flag(
                    category="mismatch",
                    severity="high",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title=f"Father Name Mismatch on {doc_label}",
                    detail=(
                        f"Father name '{person['father_name_mm']}' conflicts "
                        f"with {doc_label} '{doc['extracted_father_mm']}'."
                    ),
                )

            # DOB check
            if str(person["dob"]) != str(doc["extracted_dob"]):
                add_flag(
                    category="mismatch",
                    severity="high",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title=f"Date of Birth Discrepancy on {doc_label}",
                    detail=(
                        f"Registry DOB {person['dob']} conflicts with "
                        f"{doc_label} DOB {doc['extracted_dob']}."
                    ),
                )

            # Conflicting origin/residence city on document
            doc_city = str(doc["extracted_city"]).strip()
            reg_city = str(person["current_city"]).strip()
            orig_city = str(person["origin_city"]).strip()
            if doc_city and reg_city and doc_city.lower() not in (
                reg_city.lower(),
                orig_city.lower(),
            ):
                add_flag(
                    category="fraud_anomaly",
                    severity="medium",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title=f"Conflicting City on {doc_label}",
                    detail=(
                        f"{doc_label} lists city '{doc_city}', which conflicts "
                        f"with registered current '{reg_city}' and origin '{orig_city}'."
                    ),
                )

            # Explicit document mismatch flag if not already captured
            if int(doc["is_mismatch"]) == 1 and doc["mismatch_note"]:
                add_flag(
                    category="mismatch",
                    severity="medium",
                    person_name=p_name,
                    person_nrc=p_nrc,
                    deg=p_deg,
                    title=f"Document Anomaly ({doc_label})",
                    detail=str(doc["mismatch_note"]),
                )

    # 3. Parent-child impossible age gap check across traversed edges
    for edge in edges:
        if edge["relation_type"] != "parent":
            continue
        child = nodes.get(int(edge["from_id"]))
        parent = nodes.get(int(edge["to_id"]))
        if not child or not parent:
            continue
        c_year = _parse_year(str(child["dob"]))
        p_year = _parse_year(str(parent["dob"]))
        if c_year and p_year:
            age_gap = c_year - p_year
            if age_gap < 14:
                add_flag(
                    category="fraud_anomaly",
                    severity="high",
                    person_name=f"{child['name_mm']} ({child['name_en']})",
                    person_nrc=str(child["nrc"]),
                    deg=int(child["degree"]),
                    title="Impossible Parent-Child Age Gap",
                    detail=(
                        f"Parent {parent['name_en']} (DOB {parent['dob']}) and "
                        f"child {child['name_en']} (DOB {child['dob']}) have "
                        f"an age gap of {age_gap} years."
                    ),
                )

    summary = (
        f"Traversed {len(nodes)} connected "
        f"{'person' if len(nodes) == 1 else 'persons'} up to {degree}-degree "
        f"for {root['name_en']} ({root['nrc']}). "
        f"Found {len(flags)} {'flag' if len(flags) == 1 else 'flags'}."
    )

    return {
        "found": True,
        "root_person": {
            "id": str(root["id"]),
            "name_mm": root["name_mm"],
            "name_en": root["name_en"],
            "nrc": root["nrc"],
            "household_serial": nodes[int(root["id"])].get("household_serial"),
        },
        "degree": degree,
        "checked_persons": len(nodes),
        "flags": flags,
        "summary": summary,
    }


def list_cases_from_db(conn: sqlite3.Connection) -> list[dict[str, Any]]:
    rows = conn.execute(
        "SELECT * FROM cases ORDER BY submitted_date DESC"
    ).fetchall()
    result = []
    for r in rows:
        result.append(
            {
                "caseId": r["case_id"],
                "applicantNameMm": r["applicant_name_mm"],
                "applicantNameEn": r["applicant_name_en"],
                "documentType": r["document_type"],
                "status": r["status"],
                "submittedDate": r["submitted_date"],
                "extractedFields": json.loads(r["extracted_fields_json"]),
                "familyMembers": json.loads(r["family_members_json"]),
                "aiSummary": r["ai_summary"],
                "isDemoFixture": bool(r["is_demo_fixture"]),
            }
        )
    return result

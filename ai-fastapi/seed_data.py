"""Idempotent synthetic Burmese/English demo data seeder for MyanPass SQLite."""

from __future__ import annotations

import json
import sqlite3
from pathlib import Path

from database import DB_PATH, get_connection, init_db


def seed_database(db_path: Path = DB_PATH, force: bool = False) -> None:
    init_db(db_path)
    with get_connection(db_path) as conn:
        existing = conn.execute("SELECT COUNT(*) FROM households").fetchone()[0]
        if existing > 0 and not force:
            return

        if force:
            conn.executescript(
                """
                DELETE FROM cases;
                DELETE FROM documents;
                DELETE FROM relationships;
                DELETE FROM persons;
                DELETE FROM households;
                """
            )

        # ------------------------------------------------------------------
        # Households (Synthetic Demo Fixtures)
        # ------------------------------------------------------------------
        households = [
            ("HH-DEMO-1001", "Zabuthiri", "Naypyitaw", "Naypyitaw Union Territory"),
            ("HH-DEMO-90421", "Maha Aungmyay", "Mandalay", "Mandalay Region"),
            ("HH-DEMO-3003", "Hlaing", "Yangon", "Yangon Region"),
            ("HH-DEMO-4004", "Pathein", "Pathein", "Ayeyarwady Region"),
        ]
        hh_ids: dict[str, int] = {}
        for serial, township, city, region in households:
            cur = conn.execute(
                """
                INSERT INTO households (serial_number, township, city, region, is_demo_fixture, created_at)
                VALUES (?, ?, ?, ?, 1, '2027-01-12T09:00:00')
                """,
                (serial, township, city, region),
            )
            hh_ids[serial] = int(cur.lastrowid)

        # ------------------------------------------------------------------
        # Persons (Synthetic Demo Fixtures)
        # ------------------------------------------------------------------
        def add_person(
            hh_serial: str,
            name_mm: str,
            name_en: str,
            father_mm: str,
            father_en: str,
            nrc: str,
            dob: str,
            profession: str,
            education: str,
            current_city: str,
            origin_city: str,
            township: str,
            is_head: int = 0,
        ) -> int:
            cur = conn.execute(
                """
                INSERT INTO persons (
                    household_id, name_mm, name_en, father_name_mm, father_name_en,
                    nrc, dob, profession, education, current_city, origin_city,
                    township, is_household_head, is_demo_fixture
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
                """,
                (
                    hh_ids[hh_serial],
                    name_mm,
                    name_en,
                    father_mm,
                    father_en,
                    nrc,
                    dob,
                    profession,
                    education,
                    current_city,
                    origin_city,
                    township,
                    is_head,
                ),
            )
            return int(cur.lastrowid)

        # Household HH-DEMO-1001 (Naypyitaw / Taunggyi + Engineer/Teacher/Housewife/Nurse)
        p_zaw_lin = add_person(
            "HH-DEMO-1001",
            "မောင်ဇော်လင်း (နမူနာ)",
            "Maung Zaw Lin (Demo)",
            "ဦးကျော်မြင့်",
            "U Kyaw Myint",
            "12/MRK(N)123456",
            "1994-05-18",
            "Electrical Engineer",
            "B.E (Electrical Power)",
            "Naypyitaw",
            "Taunggyi",
            "Zabuthiri",
            is_head=1,
        )
        p_kyaw_myint = add_person(
            "HH-DEMO-1001",
            "ဦးကျော်မြင့် (နမူနာ)",
            "U Kyaw Myint (Demo)",
            "ဦးဘတင်",
            "U Ba Tin",
            "13/TAUNGGYI(N)000101",
            "1965-03-10",
            "Teacher",
            "B.Ed",
            "Taunggyi",
            "Kalaw",
            "Taunggyi",
        )
        p_khin_aye = add_person(
            "HH-DEMO-1001",
            "ဒေါ်ခင်အေး (နမူနာ)",
            "Daw Khin Aye (Demo)",
            "ဦးစံလှ",
            "U San Hla",
            "13/TAUNGGYI(N)000102",
            "1967-08-22",
            "Housewife",
            "High School",
            "Taunggyi",
            "Nyaungshwe",
            "Taunggyi",
        )
        p_su_myat = add_person(
            "HH-DEMO-1001",
            "မစုမြတ် (နမူနာ)",
            "Ma Su Myat (Demo)",
            "ဦးမြင့်သိန်း",
            "U Myint Thein",
            "9/MAHAMA(N)000450",
            "1996-01-14",
            "Nurse",
            "B.N.Sc (Nursing)",
            "Naypyitaw",
            "Mandalay",
            "Zabuthiri",
        )
        p_ba_tin = add_person(
            "HH-DEMO-1001",
            "ဦးဘတင် (နမူနာ)",
            "U Ba Tin (Demo)",
            "ဦးထွန်း",
            "U Htun",
            "13/KALAW(N)000019",
            "1940-11-02",
            "Retired Farmer",
            "Primary",
            "Kalaw",
            "Kalaw",
            "Kalaw",
        )
        p_son = add_person(
            "HH-DEMO-1001",
            "မောင်ထက်အောင် (နမူနာ)",
            "Maung Htet Aung (Demo)",
            "ဦးဇော်လင်း",
            "U Zaw Lin",
            "12/MRK(N)000901",
            "2016-04-12",
            "Student",
            "Grade 10",
            "Naypyitaw",
            "Naypyitaw",
            "Zabuthiri",
        )
        p_daughter = add_person(
            "HH-DEMO-1001",
            "မဆုမြတ်နိုး (နမူနာ)",
            "Ma Su Myat Noe (Demo)",
            "ဦးဇော်လင်း",
            "U Zaw Lin",
            "12/MRK(N)000902",
            "2019-09-03",
            "Student",
            "Grade 6",
            "Naypyitaw",
            "Naypyitaw",
            "Zabuthiri",
        )
        p_brother = add_person(
            "HH-DEMO-1001",
            "ကိုမင်းခန့် (နမူနာ)",
            "Ko Min Khant (Demo)",
            "ဦးကျော်မြင့်",
            "U Kyaw Myint",
            "13/TAUNGGYI(N)000511",
            "1992-07-21",
            "Civil Engineer",
            "B.E (Civil)",
            "Yangon",
            "Taunggyi",
            "Kamayut",
        )

        # Household HH-DEMO-90421 (Spelling Variance & Name Mismatch)
        p_aye_myat = add_person(
            "HH-DEMO-90421",
            "မအေးမြတ်သူ (နမူနာ)",
            "Ma Aye Myat Thu (Demo)",
            "ဦးတင်မောင်",
            "U Tin Maung",
            "9/MAHAMA(N)000511",
            "1998-11-03",
            "Accountant",
            "B.Com",
            "Mandalay",
            "Mandalay",
            "Maha Aungmyay",
        )
        p_tin_maung = add_person(
            "HH-DEMO-90421",
            "ဦးတင်မောင် (နမူနာ)",
            "U Tin Maung (Demo)",
            "ဦးမောင်ကြီး",
            "U Maung Gyi",
            "9/MAHAMA(N)000214",
            "1968-04-19",
            "Shopkeeper",
            "Middle School",
            "Mandalay",
            "Sagaing",
            "Maha Aungmyay",
            is_head=1,
        )

        # Household HH-DEMO-3003 (Duplicate NRC Collision)
        p_thant_zin = add_person(
            "HH-DEMO-3003",
            "ကိုသန့်ဇင်ထွန်း (နမူနာ)",
            "Ko Thant Zin Htun (Demo)",
            "ဦးမြင့်ဆွေ",
            "U Myint Swe",
            "12/HLAING(N)000319",
            "1993-09-12",
            "Civil Technician",
            "Diploma",
            "Yangon",
            "Yangon",
            "Hlaing",
            is_head=1,
        )
        add_person(
            "HH-DEMO-3003",
            "ကိုသန့်ဇင် (နမူနာ - ထပ်)",
            "Ko Thant Zin (Demo Duplicate)",
            "ဦးမြင့်ဆွေ",
            "U Myint Swe",
            "9/PAMALA(N)000319",
            "1993-09-12",
            "Driver",
            "High School",
            "Pyin Oo Lwin",
            "Pyin Oo Lwin",
            "Pyin Oo Lwin",
        )

        # Household HH-DEMO-4004 (DOB Discrepancy + Impossible Parent-Child Age Gap)
        p_hnin_wai = add_person(
            "HH-DEMO-4004",
            "မနှင်းဝေလွင် (နမူနာ)",
            "Ma Hnin Wai Lwin (Demo)",
            "ဦးကျော်စိုး",
            "U Kyaw Soe",
            "14/PATHEIN(N)000512",
            "1993-08-14",
            "Software Analyst",
            "B.C.Sc",
            "Pathein",
            "Pathein",
            "Pathein",
            is_head=1,
        )
        p_san_san = add_person(
            "HH-DEMO-4004",
            "ဒေါ်စန်းစန်းမြင့် (နမူနာ)",
            "Daw San San Myint (Demo)",
            "ဦးလှမောင်",
            "U Hla Maung",
            "14/PATHEIN(N)000198",
            "1984-06-01",  # 9-year gap with child -> triggers impossible age gap fraud flag!
            "Merchant",
            "High School",
            "Pathein",
            "Hinthada",
            "Pathein",
        )

        # ------------------------------------------------------------------
        # Bidirectional Relationships
        # ------------------------------------------------------------------
        def link_parent_child(parent_id: int, child_id: int) -> None:
            conn.execute(
                "INSERT OR IGNORE INTO relationships (from_person_id, to_person_id, relation_type) VALUES (?, ?, 'parent')",
                (child_id, parent_id),
            )
            conn.execute(
                "INSERT OR IGNORE INTO relationships (from_person_id, to_person_id, relation_type) VALUES (?, ?, 'child')",
                (parent_id, child_id),
            )

        def link_spouse(a_id: int, b_id: int) -> None:
            conn.execute(
                "INSERT OR IGNORE INTO relationships (from_person_id, to_person_id, relation_type) VALUES (?, ?, 'spouse')",
                (a_id, b_id),
            )
            conn.execute(
                "INSERT OR IGNORE INTO relationships (from_person_id, to_person_id, relation_type) VALUES (?, ?, 'spouse')",
                (b_id, a_id),
            )

        def link_sibling(a_id: int, b_id: int) -> None:
            conn.execute(
                "INSERT OR IGNORE INTO relationships (from_person_id, to_person_id, relation_type) VALUES (?, ?, 'sibling')",
                (a_id, b_id),
            )
            conn.execute(
                "INSERT OR IGNORE INTO relationships (from_person_id, to_person_id, relation_type) VALUES (?, ?, 'sibling')",
                (b_id, a_id),
            )

        # HH-DEMO-1001 graph (1-degree & 2-degree with Son, Daughter, Brother)
        link_parent_child(p_kyaw_myint, p_zaw_lin)
        link_parent_child(p_khin_aye, p_zaw_lin)
        link_spouse(p_zaw_lin, p_su_myat)
        link_spouse(p_kyaw_myint, p_khin_aye)
        link_parent_child(p_zaw_lin, p_son)
        link_parent_child(p_zaw_lin, p_daughter)
        link_parent_child(p_su_myat, p_son)
        link_parent_child(p_su_myat, p_daughter)
        link_sibling(p_zaw_lin, p_brother)
        link_parent_child(p_ba_tin, p_kyaw_myint)  # 2-degree from Maung Zaw Lin

        # HH-DEMO-90421 graph
        link_parent_child(p_tin_maung, p_aye_myat)

        # HH-DEMO-4004 graph
        link_parent_child(p_san_san, p_hnin_wai)

        # ------------------------------------------------------------------
        # Documents (for cross-document verification)
        # ------------------------------------------------------------------
        docs = [
            # Clean NRC for Maung Zaw Lin
            (
                p_zaw_lin,
                hh_ids["HH-DEMO-1001"],
                "nrc",
                "12/MRK(N)123456",
                "မောင်ဇော်လင်း (နမူနာ)",
                "Maung Zaw Lin (Demo)",
                "ဦးကျော်မြင့်",
                "1994-05-18",
                "Naypyitaw",
                0.98,
                0,
                None,
            ),
            # 2-degree slight spelling variance on grandfather U Ba Tin's Form 66/6
            (
                p_ba_tin,
                hh_ids["HH-DEMO-1001"],
                "householdList",
                "HH-DEMO-1001",
                "ဦးဘတင် (နမူနာ)",
                "U Ba Tin (Demo)",
                "ဦးထွန်းဝင်း",  # slight variance vs ဦးထွန်း
                "1940-11-02",
                "Kalaw",
                0.89,
                1,
                "2-degree legacy Form 66/6 shows father name 'ဦးထွန်းဝင်း' vs 'ဦးထွန်း'.",
            ),
            # Spelling variance on Ma Aye Myat Thu's Form 66/6
            (
                p_aye_myat,
                hh_ids["HH-DEMO-90421"],
                "householdList",
                "HH-DEMO-90421",
                "မအေးမြတ်စု (နမူနာ)",
                "Ma Aye Myat Su (Demo)",
                "ဦးတင်အောင်",
                "1998-11-03",
                "Mandalay",
                0.84,
                1,
                "Form 66/6 lists 'မအေးမြတ်စု' & father 'ဦးတင်အောင်' vs NRC 'မအေးမြတ်သူ' & 'ဦးတင်မောင်'.",
            ),
            # Duplicate NRC document for Ko Thant Zin Htun
            (
                p_thant_zin,
                hh_ids["HH-DEMO-3003"],
                "nrc",
                "12/HLAING(N)000319",
                "ကိုသန့်ဇင်ထွန်း (နမူနာ)",
                "Ko Thant Zin Htun (Demo)",
                "ဦးမြင့်ဆွေ",
                "1993-09-12",
                "Yangon",
                0.97,
                1,
                "Duplicate serial 000319 detected in Pyin Oo Lwin (9/PAMALA(N)000319).",
            ),
            # Passport DOB & City conflict for Ma Hnin Wai Lwin
            (
                p_hnin_wai,
                hh_ids["HH-DEMO-4004"],
                "passport",
                "MDEMO992841",
                "မနှင်းဝေလွင် (နမူနာ)",
                "Ma Hnin Wai Lwin (Demo)",
                "ဦးကျော်စိုး",
                "1992-08-14",  # 1-year offset from 1993-08-14
                "Bago",  # Conflicting city vs Pathein
                0.96,
                1,
                "Passport MRZ DOB (1992-08-14) & city (Bago) conflict with Form 66/6.",
            ),
        ]
        conn.executemany(
            """
            INSERT INTO documents (
                person_id, household_id, doc_type, serial_or_number,
                extracted_name_mm, extracted_name_en, extracted_father_mm,
                extracted_dob, extracted_city, confidence, is_mismatch, mismatch_note
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            docs,
        )

        # ------------------------------------------------------------------
        # Cases (for Review Queue & Split-Screen Verification)
        # ------------------------------------------------------------------
        cases = [
            (
                "MP-DEMO-2027-001",
                p_zaw_lin,
                hh_ids["HH-DEMO-1001"],
                "မောင်ဇော်လင်း (နမူနာ)",
                "Maung Zaw Lin (Demo)",
                "nrc",
                "verified",
                "2027-01-12T09:30:00",
                [
                    {"label": "NRC Number", "value": "12/MRK(N)123456", "confidence": 0.98, "isMismatch": False, "mismatchNote": None},
                    {"label": "Profession", "value": "Electrical Engineer", "confidence": 0.96, "isMismatch": False, "mismatchNote": None},
                    {"label": "Current / Origin City", "value": "Naypyitaw / Taunggyi", "confidence": 0.97, "isMismatch": False, "mismatchNote": None},
                    {"label": "Household Serial", "value": "HH-DEMO-1001", "confidence": 0.98, "isMismatch": False, "mismatchNote": None},
                ],
                [
                    {"id": str(p_kyaw_myint), "nameMm": "ဦးကျော်မြင့် (နမူနာ)", "nameEn": "U Kyaw Myint (Demo)", "nrc": "13/TAUNGGYI(N)000101", "relationship": "Father (Teacher • Taunggyi)"},
                    {"id": str(p_khin_aye), "nameMm": "ဒေါ်ခင်အေး (နမူနာ)", "nameEn": "Daw Khin Aye (Demo)", "nrc": "13/TAUNGGYI(N)000102", "relationship": "Mother (Housewife • Taunggyi)"},
                    {"id": str(p_su_myat), "nameMm": "မစုမြတ် (နမူနာ)", "nameEn": "Ma Su Myat (Demo)", "nrc": "9/MAHAMA(N)000450", "relationship": "Spouse (Nurse • Naypyitaw)"},
                ],
                "1-degree NRC and household records match cleanly. 2-degree grandfather Form 66/6 has a minor legacy father-name spelling variance.",
            ),
            (
                "MP-DEMO-2027-002",
                p_aye_myat,
                hh_ids["HH-DEMO-90421"],
                "မအေးမြတ်သူ (နမူနာ)",
                "Ma Aye Myat Thu (Demo)",
                "householdList",
                "flagged",
                "2027-01-14T14:15:00",
                [
                    {"label": "Form 66/6 Serial", "value": "HH-DEMO-90421", "confidence": 0.95, "isMismatch": False, "mismatchNote": None},
                    {"label": "Applicant Name (MM)", "value": "မအေးမြတ်သူ", "confidence": 0.91, "isMismatch": True, "mismatchNote": "Form 66/6 lists 'မအေးမြတ်စု' (spelling variance)."},
                    {"label": "Father Name (MM)", "value": "ဦးတင်အောင်", "confidence": 0.84, "isMismatch": True, "mismatchNote": "Linked NRC lists 'ဦးတင်မောင်' (U Tin Maung)."},
                ],
                [
                    {"id": str(p_tin_maung), "nameMm": "ဦးတင်မောင် (နမူနာ)", "nameEn": "U Tin Maung (Demo)", "nrc": "9/MAHAMA(N)000214", "relationship": "Father (Shopkeeper • Mandalay)"},
                ],
                "Flagged for Burmese spelling variance on applicant and father names between Form 66/6 and NRC.",
            ),
            (
                "MP-DEMO-2027-003",
                p_thant_zin,
                hh_ids["HH-DEMO-3003"],
                "ကိုသန့်ဇင်ထွန်း (နမူနာ)",
                "Ko Thant Zin Htun (Demo)",
                "nrc",
                "flagged",
                "2027-01-15T11:05:00",
                [
                    {"label": "NRC Number", "value": "12/HLAING(N)000319", "confidence": 0.97, "isMismatch": True, "mismatchNote": "Duplicate serial collides with 9/PAMALA(N)000319 (Pyin Oo Lwin)."},
                    {"label": "Township", "value": "Hlaing, Yangon", "confidence": 0.93, "isMismatch": True, "mismatchNote": "Cross-township collision requires manual verification."},
                ],
                [],
                "Possible fraud anomaly: NRC serial 000319 appears in both Hlaing (Yangon) and Pyin Oo Lwin (Mandalay).",
            ),
            (
                "MP-DEMO-2027-004",
                p_hnin_wai,
                hh_ids["HH-DEMO-4004"],
                "မနှင်းဝေလွင် (နမူနာ)",
                "Ma Hnin Wai Lwin (Demo)",
                "passport",
                "flagged",
                "2027-01-16T16:40:00",
                [
                    {"label": "Passport Number", "value": "MDEMO992841", "confidence": 0.99, "isMismatch": False, "mismatchNote": None},
                    {"label": "Date of Birth (MRZ)", "value": "1992-08-14", "confidence": 0.96, "isMismatch": True, "mismatchNote": "Form 66/6 lists DOB 1993-08-14 (1-year offset)."},
                    {"label": "Extracted City", "value": "Bago", "confidence": 0.92, "isMismatch": True, "mismatchNote": "Conflicts with registered Pathein household."},
                ],
                [
                    {"id": str(p_san_san), "nameMm": "ဒေါ်စန်းစန်းမြင့် (နမူနာ)", "nameEn": "Daw San San Myint (Demo)", "nrc": "14/PATHEIN(N)000198", "relationship": "Mother (DOB 1984-06-01 — Age Gap Anomaly)"},
                ],
                "Flagged for Passport DOB discrepancy, conflicting city (Bago vs Pathein), and impossible parent-child age gap (9 years).",
            ),
        ]

        for cid, pid, hid, n_mm, n_en, dtype, st, sdate, ef, fm, summary in cases:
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
                    cid,
                    pid,
                    hid,
                    n_mm,
                    n_en,
                    dtype,
                    st,
                    sdate,
                    json.dumps(ef, ensure_ascii=False),
                    json.dumps(fm, ensure_ascii=False),
                    summary,
                ),
            )


if __name__ == "__main__":
    seed_database(force=True)
    print(f"Seeded SQLite database at {DB_PATH}")

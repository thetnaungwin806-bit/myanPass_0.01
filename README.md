# MyanPass — 3-Tier Hybrid Clerk Portal (Demo Fixtures Only)

Minimal, lag-free **Myanmar Immigration Department (လဝက) Clerk Portal** featuring a **progressive 4-way expandable Household Frame graph**, Light/Dark theme, and offline fallback.

> **Demo Notice:** All records, NRCs, and household serials are 100% synthetic demo fixtures. Zero real citizen PII.

## Architecture

```text
Flutter Frontend (frontend_flutter/)  ──▶  Spring Boot 3 Core (backend-spring/, :8080)  ──▶  Python FastAPI AI (ai-fastapi/, :8000)
     └─ Auto fallback to MockApiService          └─ H2 file DB + 4-way graph API              └─ SQLite + Ollama adapter (60s timeout)
```

## 3-Terminal Startup Guide

### Terminal 1 — Python FastAPI AI (`:8000`)
```powershell
cd ai-fastapi
pip install -r requirements.txt
python seed_data.py
uvicorn main:app --host 127.0.0.1 --port 8000
```

### Terminal 2 — Java Spring Boot Core (`:8080`)
Requires **Java 17+** and **Maven** (`mvn`):
```powershell
cd backend-spring
mvn spring-boot:run
```
Verify:
- `GET http://127.0.0.1:8080/api/health`
- `GET http://127.0.0.1:8080/api/graph/node/P-102-1/expand?direction=DOWN`

### Terminal 3 — Flutter Web / Edge (`frontend_flutter/`)
```powershell
cd frontend_flutter
flutter pub get
flutter run -d edge
```
*(Works instantaneously with offline `MockApiService` fallback even if Spring Boot or FastAPI is stopped.)*

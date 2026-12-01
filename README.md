# MailPilot AI – Smart Email Management Agent

> **B.Tech 2nd-Year CSE Project — Subject: AI and Applications**  
> An intelligent, security-hardened AI email management agent demonstrating NLP, Generative AI, Prompt Engineering, Vector Embeddings, Semantic Search, and Human-in-the-Loop Decision Support.

---

## Key Features
1. **AI Email Classification** — Classifies emails into 8 categories (`Important`, `Work`, `Personal`, `Education`, `Finance`, `Promotions`, `Social`, `Spam/Suspicious`) with clear explanations.
2. **AI Priority Detection** — Scores urgency (0–100) and assigns `Critical`, `High`, `Medium`, or `Low` with reasoning.
3. **Multi-Level AI Summarization** — Short summary, detailed summary, key points, important dates, deadlines, and required actions.
4. **Generative AI Smart Reply** — 5 reply tones (`Professional`, `Formal`, `Friendly`, `Short`, `Detailed`), editable draft, copy, save draft, and explicit confirmation modal before sending.
5. **NLP Task & Deadline Extraction** — Automatically converts assignments, interviews, meetings, and fee reminders into trackable tasks.
6. **MailPilot Assistant (RAG Chatbot)** — Answers inbox questions using semantic search (`Cosine Similarity`) strictly grounded in authorized emails.
7. **AI Daily Briefing** — Synthesizes highlights, unread summary, pending replies, deadlines, and suggested actions.
8. **Human-in-the-Loop Action Recommendations** — Save for later, create reminder, add task, review attachments, or reply with user approval.
9. **Demo Mode + Live Gmail OAuth 2.0** — 16 labeled Demo Mode emails out of the box, plus least-privilege `gmail.readonly` OAuth 2.0 integration.

---

## Honest AI Transparency
- MailPilot AI **does not train its own LLM**.
- Semantic understanding, classification, summarization, and reply generation use **pre-trained LLM APIs** (`Gemini` or `OpenAI`).
- Deterministic keyword/regex pre-checks (`heuristics.py`), HTML sanitization (`bleach`), and lexical TF-cosine fallback (`embeddings.py`) are explicitly labeled **Non-LLM**.
- If no LLM API key is configured, the system honestly informs the user to configure `GEMINI_API_KEY` or `OPENAI_API_KEY` rather than faking AI responses.

---

## Quick Start (Windows / PowerShell)

### 1. Backend Setup
```powershell
cd backend
copy .env.example .env
# Edit backend/.env and add GEMINI_API_KEY (or OPENAI_API_KEY)
# Optionally configure DATABASE_URL for MySQL 8.0 or keep sqlite:///./mailpilot_local.db for quick testing

.\venv\Scripts\python.exe -m uvicorn app.main:app --reload --port 8000
```

### 2. MySQL 8.0 Setup (Recommended for Production / Demo)
1. Ensure MySQL 8.0 service (`MySQL80`) is running.
2. Execute `backend/schema.sql` in MySQL Workbench or CLI to create database `mailpilot_ai` and all 11 tables.
3. Set `DATABASE_URL=mysql+pymysql://root:YOUR_PASSWORD@localhost:3306/mailpilot_ai` in `backend/.env`.

### 3. Frontend Setup
```powershell
cd frontend
cmd /c "npm run dev"
```
Open **http://localhost:5173** and click **Try Demo Mode (16 Sample Emails)**.

### 4. Run Automated Backend Tests
```powershell
cd backend
.\venv\Scripts\python.exe -m pytest -v
```

---

## Documentation
- [Architecture & AI Workflow](docs/ARCHITECTURE.md)
- [Complete College Project Report (19 Sections)](docs/PROJECT_REPORT.md)
- [12-Slide PPT Presentation Content](docs/PRESENTATION_SLIDES.md)
- [Viva Preparation Notes](docs/VIVA_NOTES.md)

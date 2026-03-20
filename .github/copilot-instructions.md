# Repository overview

This is a tiny Streamlit‑based utility for sending inspection reports by email. The whole
application lives in `app.py`; supporting shell scripts (`install.sh`, `start.sh`) manage
Python environment setup and launching. There is no backend service or tests – the tool is
packed as a macOS `.app` bundle that simply executes `app.py`.

## Big picture

* **Single Python process**: a Streamlit app running in a virtualenv. No separate modules
  or packages.
* **Data flow**: user uploads one or more PDF files → `extract_pdf_text` reads them via
  PyMuPDF → `extract_info_with_ai` sends text to the ZhipuAI API → parsed fields are placed
  back into Streamlit widgets → user may edit and then click "Send" → `send_email` uses
  `smtplib` to deliver messages.  Config (`data/config.json`) and send history
  (`data/history.json`) are persisted locally.
* **Why this structure?** simplicity: almost all logic resides in `app.py` with helper
  functions at the top. The UI is defined procedurally using Streamlit APIs, relying heavily
  on `st.session_state` to remember intermediate results when the script reruns.

## Key files and directories

```
app.py              # main application logic
install.sh          # bootstrap a Python 3 venv and install requirements
start.sh            # activate venv and run Streamlit headless
data/               # JSON config & history stored here
  config.json
  history.json
.env.example        # template for environment variables
```

There is no `.github` directory at the moment; this file will be created/updated by agents.

## Setup & common workflows

1. **Install**: run `./install.sh` from repository root.  It creates a `venv`, installs
   packages from `requirements.txt`, and copies `.env.example` to `.env` if needed.
2. **Configure**: edit `.env` and set `AI_API_KEY=…`.  The key is read by
   `extract_info_with_ai` using [`python-dotenv`](https://pypi.org/project/python-dotenv/).
3. **Launch**: either double‑click the `.app` bundle (macOS only) or execute `./start.sh`.
   The Streamlit UI will open on `http://localhost:8501`.  Ctrl‑C stops the server.

There are no automated tests; you can run Python code directly in the `venv` to experiment.

## Project conventions and patterns

* **Single‑file logic** – add new features by editing `app.py`. Secondary helper files rarely
  exist; if more modules are needed, create them under the project root and import them
directly.
* **Streamlit usage**
  * Use `st.sidebar` for persistent configuration inputs.
  * Cache extracted data in `st.session_state` so that subsequent reruns don’t repeat
    expensive work (`extracted_reports`, `all_emails`, `last_files_count`).
  * When building default subject/body text, compare against `session_state` values to
    avoid overwriting user edits.
  * Buttons (`st.button`) trigger re‑runs; explicit `st.rerun()` is used after clearing
    session state.
* **Error handling** – helper functions generally return `(result, error)` tuples.  The
  caller checks for `error` and shows `st.warning`/`st.error` messages rather than throwing.
* **File I/O** – JSON files in `data/` are read/written with `load_config`/`save_config`
  and similarly for `history`.  Helpers create the directory if it doesn’t exist.
* **AI output** – the prompt in `extract_info_with_ai` instructs the model to return pure
  JSON. The function strips code fences and `json` markers before parsing; new fields should
  be added to the prompt and the code that reads the response.
* **Email sending** – `send_email` constructs a `MIMEMultipart` message and uses
  `smtpdm.aliyun.com:465` with SSL.  Credentials and sender name come from config.
  cc addresses are comma‑separated strings.
* **PDF text extraction** – uses `fitz` (PyMuPDF) to read each page’s text; broken PDFs
  return `None` and generate a warning.

## Integration points

* **ZhipuAI SDK**: imported as `from zhipuai import ZhipuAI`.  The model is hard‑coded to
  `glm-4-flash` with low temperature.  Modules outside Python (e.g. the macOS bundle) merely
  wrap the same script.
* **SMTP**: Aliyun SMTP server is the only email provider used.  Changing providers requires
  adjusting `send_email`.
* **Environment**: `AI_API_KEY` only.  There are no other external config values – everything
  is stored locally.

## Editing & extensions

When modifying the app:

* Keep helper functions at the top of `app.py`.  UI code begins with `st.set_page_config`.
* When adding new session state keys, pick names that won’t collide with existing ones (see
  existing usage of `email_subject`, `email_body`, `last_default_subject`, etc.).
* Reruns are triggered by Streamlit automatically; avoid loops. Use `with st.spinner(...)` for
  long operations.
* Any new dependency must be added to `requirements.txt` and the `install.sh` script will
  pick it up on next run.
* Use Chinese comments only when they clarify user-facing text; most code is already Chinese
  (UI strings) so keep new labels in Simplified Chinese.

## Common development tasks

* **Debugging**: run `python app.py` while `streamlit` is not running to exercise functions
  directly (e.g. call `extract_pdf_text(open('sample.pdf','rb'))`).  The `venv` created by
  `install.sh` can be activated manually with `source venv/bin/activate`.
* **Adding a build**: the macOS `.app` bundle is produced externally; it merely contains the
  same `start.sh` logic.  There is no build script inside this repo.

## Notes for AI agents

* Focus on `app.py` – it is the single source of truth.  There’s no complex service
  orchestration or CI pipeline to be aware of.
* The project assumes macOS and uses Chinese-language UI strings; stick to those for
  consistency.
* New features often involve updating the Streamlit form, modifying prompt text, and
  adjusting the JSON stored in `data/`.  No unit tests exist, so manual verification via
  running the app is expected.

---

Any missing details or unclear sections? Let me know and I can refine these instructions.
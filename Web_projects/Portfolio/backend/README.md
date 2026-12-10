# REST API Server (Lab 03)

Educational REST API backend built with FastAPI, SQLAlchemy 2.0, and SQLite.

## Local setup

1. Change to the backend directory:
   ```bash
   cd backend
   ```

2. Create a Python virtual environment:
   ```bash
   python -m venv .venv
   ```

3. Activate the environment:
   * **Windows (PowerShell / CMD):**
     ```bash
     .venv\Scripts\activate
     ```
   * **Linux / macOS:**
     ```bash
     source .venv/bin/activate
     ```

4. Install the required packages:
   ```bash
   pip install -r requirements.txt
   ```

5. Start the development server:
   ```bash
   python run.py
   ```

The server is available at `http://127.0.0.1:8000`.
Interactive Swagger UI documentation: `http://127.0.0.1:8000/docs`

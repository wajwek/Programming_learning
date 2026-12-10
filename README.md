# Programming Learning

Personal archive of programming exercises, laboratory work, and small projects.

## Repository layout

- [`Bash/`](Bash/) - shell scripting exercises and text-processing tasks;
- [`PowerShell/`](PowerShell/) - Windows administration, event-log analysis, and PowerShell exercises;
- [`Python_programs/`](Python_programs/) - Python basics, algorithms, data structures, and file handling;
- [`C_programs/`](C_programs/) - C fundamentals, operating-system exercises, and networking;
- [`Cpp_programs/`](Cpp_programs/) - C++ basics, object-oriented programming, memory, and concurrency;
- [`Web_projects/`](Web_projects/) - websites and web applications.

## Bash

The Bash archive is split into:

- `scripts/` - executable Bash scripts with descriptive names;
- `data/` - input files used by the exercises;
- `docs/` - exercise descriptions.

Generated reports and local system snapshots are not part of the archive. They are written to `Bash/outputs/` when needed and ignored by Git.

## PowerShell

The PowerShell archive is split into:

- `scripts/basic/` - file operations, inventories, hidden files, and alternate data streams;
- `scripts/advanced/` - process, environment, event-log, system-health, and authentication analysis;
- `data/` - safe sample input files;
- `docs/` - basic, advanced, and alternate-data-stream exercise descriptions.

Generated reports are written to `PowerShell/outputs/` and ignored by Git. Some advanced scripts require Windows and appropriate permissions, especially scripts that read the `Security` event log or inspect NTFS alternate data streams.

## Portfolio project

[`Web_projects/Portfolio/`](Web_projects/Portfolio/) contains a small website with an HTML, CSS, and JavaScript frontend and a FastAPI backend using SQLAlchemy and SQLite.

### Run the backend

From the repository root:

```bash
cd Web_projects/Portfolio/backend
python -m venv .venv
source .venv/bin/activate
# Windows PowerShell: .venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python run.py
```

In a second terminal, serve the frontend:

```bash
python -m http.server 5500 --bind 127.0.0.1 --directory Web_projects/Portfolio/frontend
```

Open <http://127.0.0.1:5500>. The API runs at <http://127.0.0.1:8000>, with interactive documentation at <http://127.0.0.1:8000/docs>.

# MERS Student & Teacher Information System

A Django CRUD app for managing student and teacher records. The portal contains a student directory and a teacher directory, with create, list, search, update, and delete flows. The visual theme is minimalist navy and slate with simple, responsive layouts.

## Run on Windows

1. Install Python 3.14 and make sure the `py` launcher (or `python`) is available in Command Prompt.
2. Open `teacher_information_system` and double-click `run.bat`.
3. Open <http://127.0.0.1:8000/> in your browser.

The first run creates a local virtual environment, installs the packages in `requirements.txt`, applies database migrations to PostgreSQL, and starts the development server. The portal uses two PostgreSQL databases: `student_information_db` for students and Django's built-in tables, and `teacher_information_db` for teacher records.

## Manual setup

### Set up PostgreSQL and start the portal

Connect to the local PostgreSQL server in pgAdmin. From the project root, run the setup script in a visible PowerShell window. It securely prompts for the `postgres` password, creates the two databases if needed, applies migrations, and starts Django:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup_postgres.ps1
```

The manual commands, from the `teacher_information_system` folder, are:

```powershell
py -3 -m venv .venv
.venv\Scripts\python.exe -m pip install -r ..\requirements.txt
$env:DB_USER = "postgres"
$env:DB_PASSWORD = Read-Host "PostgreSQL password"
.venv\Scripts\python.exe manage.py migrate
.venv\Scripts\python.exe manage.py migrate --database=teachers
.venv\Scripts\python.exe manage.py runserver
```

Connection settings can also be overridden with `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`, or the corresponding `TEACHER_DB_*` variables for the teacher database.

In pgAdmin, refresh the server and expand **Databases** to see both databases and their Django tables. The existing SQLite file is not copied to PostgreSQL automatically.

The student app code is included in `student_information_system` and is loaded by the integrated portal settings in `teacher_information_system`.



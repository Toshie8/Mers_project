# MERS Student & Teacher Information System

A single Django project for managing student and teacher records. It contains one manage.py and two Django apps, students and teachers, with create, list, search, update, and delete flows. The visual theme is minimalist navy and slate with simple, responsive layouts.

## Run on Windows

1. Install Python 3.14 and make sure the `py` launcher (or `python`) is available in Command Prompt.
2. Double-click `run.bat` in the project root.
3. Open <http://127.0.0.1:8000/> in your browser.

The first run creates a local virtual environment, installs the packages in `requirements.txt`, applies database migrations to PostgreSQL, and starts the development server. The portal uses two PostgreSQL databases: `student_information_db` for students and Django's built-in tables, and `teacher_information_db` for teacher records.

## Manual setup

### Set up PostgreSQL and start the portal

Connect to the local PostgreSQL server in pgAdmin. From the project root, run the setup script in a visible PowerShell window. It securely prompts for the `postgres` password, creates the two databases if needed, applies migrations, and starts Django:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup_postgres.ps1
```

The manual commands, from the project root, are:

```powershell
py -3 -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements.txt
$env:DB_USER = "postgres"
$env:DB_PASSWORD = Read-Host "PostgreSQL password"
.venv\Scripts\python.exe manage.py migrate
.venv\Scripts\python.exe manage.py migrate --database=teachers
.venv\Scripts\python.exe manage.py runserver
```

Connection settings can also be overridden with `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`, or the corresponding `TEACHER_DB_*` variables for the teacher database. For a hosted PostgreSQL service, set `DATABASE_URL` to its PostgreSQL connection URL. Set `TEACHER_DATABASE_URL` only when teacher records use a separate database; otherwise both apps use `DATABASE_URL`.

In pgAdmin, refresh the server and expand **Databases** to see both databases and their Django tables. The existing SQLite file is not copied to PostgreSQL automatically.

The Django project and both apps are at the repository root so Vercel can detect `manage.py` and `requirements.txt`.

## Vercel deployment

The Vercel project uses the Django framework preset and has `DJANGO_SECRET_KEY` configured in Production. Add the hosted PostgreSQL connection URL as the `DATABASE_URL` Production environment variable in Vercel, then redeploy. Without it, student and teacher list pages cannot connect to a database.



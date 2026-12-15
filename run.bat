@echo off
setlocal
cd /d "%~dp0"
if not defined DJANGO_SECRET_KEY set "DJANGO_DEBUG=True"
if exist "%LocalAppData%\Programs\Python\Python314\python.exe" set "PATH=%LocalAppData%\Programs\Python\Python314;%LocalAppData%\Programs\Python\Python314\Scripts;%PATH%"
where py >nul 2>nul
if errorlevel 1 (
    set "PYTHON=python"
) else (
    set "PYTHON=py -3"
)
if not exist .venv\Scripts\python.exe (
    %PYTHON% -m venv .venv
    if errorlevel 1 goto :failed
)
.venv\Scripts\python.exe -m pip install -r requirements.txt
if errorlevel 1 goto :failed
.venv\Scripts\python.exe manage.py migrate
if errorlevel 1 goto :failed
.venv\Scripts\python.exe manage.py migrate --database=teachers
if errorlevel 1 goto :failed
.venv\Scripts\python.exe manage.py runserver
exit /b %errorlevel%
:failed
echo.
echo Setup failed. Confirm Python is installed and available as py or python.
pause

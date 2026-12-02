@echo off
title Lab08 - Setup
cd /d "%~dp0"
set PY=
python --version >nul 2>nul && set PY=python
if not defined PY py --version >nul 2>nul && set PY=py
if not defined PY for /d %%D in ("%LocalAppData%\Programs\Python\Python3*") do if exist "%%D\python.exe" set PY="%%D\python.exe"
if not defined PY for /d %%D in ("%ProgramFiles%\Python3*") do if exist "%%D\python.exe" set PY="%%D\python.exe"
if not defined PY (
  echo.
  echo Python was not found on this computer.
  echo Install it from https://www.python.org/downloads/ and tick "Add python.exe to PATH".
  pause
  exit /b
)
echo Using Python: %PY%
echo Creating a fresh virtual environment (.venv) ...
if not exist .venv %PY% -m venv .venv
call .venv\Scripts\activate.bat
echo Installing Flask, Flask-RESTful, Flask-SQLAlchemy, Flask-Migrate, Flask-CORS, PyMySQL ...
python -m pip install --upgrade pip >nul
python -m pip install Flask Flask-RESTful Flask-SQLAlchemy Flask-Migrate Flask-CORS PyMySQL
echo.
echo ===== Setup finished. Now run 2_create_db.bat =====
pause

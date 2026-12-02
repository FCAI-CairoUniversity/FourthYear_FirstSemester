@echo off
title Lab08 - Create the SQLite database: migrations + seed
cd /d "%~dp0todo-flask-app"
call ..\.venv\Scripts\activate.bat
set FLASK_APP=app.py
set DATABASE_URL=
if exist migrations goto upgrade
echo.
echo ===== Step 1: flask db init - creates the migrations folder =====
python -m flask db init
echo.
echo ===== Step 2: flask db migrate - reads models.py and writes a migration script =====
python -m flask db migrate -m "Initial migration."
goto upgrade_now
:upgrade
echo The migrations folder already exists, so init and migrate are skipped.
:upgrade_now
echo.
echo ===== Step 3: flask db upgrade - runs the script and creates the todo table =====
python -m flask db upgrade
echo.
echo ===== Step 4: seed - adds the 4 sample todos, only if the table is empty =====
python ..\seed_if_empty.py
echo.
echo ===== Done. The database is todo-flask-app\instance\todos.db. Now run 3_run_api.bat =====
pause

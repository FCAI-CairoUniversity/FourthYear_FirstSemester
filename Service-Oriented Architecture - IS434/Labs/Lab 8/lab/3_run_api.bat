@echo off
title Lab08 - Todo API on SQLite (port 5000)
cd /d "%~dp0todo-flask-app"
call ..\.venv\Scripts\activate.bat
set DATABASE_URL=
echo Starting the API. Your browser will open http://127.0.0.1:5000/todos
echo KEEP THIS WINDOW OPEN, then run 4_run_frontend.bat
start "" cmd /c "timeout /t 3 >nul & start http://127.0.0.1:5000/todos"
python app.py
pause

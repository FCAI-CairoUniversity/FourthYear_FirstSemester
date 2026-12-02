@echo off
title Lab08 - todo-frontend (port 5500)
cd /d "%~dp0"
call .venv\Scripts\activate.bat
echo Serving todo-frontend on http://127.0.0.1:5500
echo The API window must stay open.
start "" cmd /c "timeout /t 2 >nul & start http://127.0.0.1:5500"
python serve_frontend.py
pause

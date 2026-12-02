@echo off
title Lab08 - What is inside todos.db
cd /d "%~dp0"
call .venv\Scripts\activate.bat
python show_db.py
pause

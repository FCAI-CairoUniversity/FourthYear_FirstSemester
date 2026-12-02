@echo off
title Lab08 - Todo API on MySQL (port 5000)
cd /d "%~dp0todo-flask-app"
call ..\.venv\Scripts\activate.bat
echo This switches the SAME API from SQLite to MySQL without changing any code.
echo MySQL must be installed and running on this computer.
echo.
python ..\mysql_prepare.py
if errorlevel 1 (
  pause
  exit /b
)
set /p DATABASE_URL=<..\.mysql_url.txt
del ..\.mysql_url.txt
echo.
echo Starting the API on MySQL. Your browser will open http://127.0.0.1:5000/todos
start "" cmd /c "timeout /t 3 >nul & start http://127.0.0.1:5000/todos"
python app.py
pause

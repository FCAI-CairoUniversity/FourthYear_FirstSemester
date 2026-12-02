# Prints the rows of the todo table in the SQLite database.
import os
import sqlite3

path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "todo-flask-app", "instance", "todos.db")
print("Database file:", path)
if not os.path.exists(path):
    print("  (no database yet: run 2_create_db.bat first)")
else:
    rows = sqlite3.connect(path).execute("SELECT id, title, description, done FROM todo").fetchall()
    if not rows:
        print("  (table is empty)")
    for row_id, title, description, done in rows:
        print(f"  id={row_id}  done={bool(done)}  title={title}  description={description}")

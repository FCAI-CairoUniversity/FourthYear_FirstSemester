# Asks for the MySQL user and password, creates the todos_db database,
# creates the tables with the existing migration (flask db upgrade) and adds the sample todos.
import getpass
import os
import sys
from urllib.parse import quote_plus

import pymysql

APP_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "todo-flask-app")
sys.path.insert(0, APP_DIR)
os.chdir(APP_DIR)

user = input("MySQL username (usually root): ").strip() or "root"
password = getpass.getpass("MySQL password (typing is hidden): ")

try:
    conn = pymysql.connect(host="localhost", port=3306, user=user, password=password)
    conn.cursor().execute("CREATE DATABASE IF NOT EXISTS todos_db")
    conn.close()
except Exception as error:
    print("\nCould not connect to MySQL:", error)
    print("Check that MySQL is running and that the username and password are right.")
    sys.exit(1)

url = f"mysql+pymysql://{quote_plus(user)}:{quote_plus(password)}@localhost:3306/todos_db"
os.environ["DATABASE_URL"] = url

from flask_migrate import upgrade  # noqa: E402
from app import create_app  # noqa: E402
from extensions import db  # noqa: E402
from models import Todo  # noqa: E402

app = create_app()
with app.app_context():
    if not os.path.isdir("migrations"):
        print("Run 2_create_db.bat first: it creates the migrations folder.")
        sys.exit(1)
    upgrade()
    print("Tables created in MySQL database todos_db (flask db upgrade).")
    if Todo.query.count() == 0:
        db.session.add_all([
            Todo(title="Buy groceries", description="Milk, Bread, Eggs, Fruit", done=False),
            Todo(title="Read a book", description="Finish reading Flask documentation", done=False),
            Todo(title="Workout", description="30 minutes running", done=True),
            Todo(title="Call Alice", description="Discuss project status", done=False),
        ])
        db.session.commit()
        print("Sample todos added to MySQL.")

with open(os.path.join("..", ".mysql_url.txt"), "w") as f:
    f.write(url)

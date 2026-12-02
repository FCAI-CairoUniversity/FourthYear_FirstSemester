# Runs seed.py only when the todo table is empty, so running it twice adds no duplicates.
import os
import runpy
import sys

APP_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "todo-flask-app")
sys.path.insert(0, APP_DIR)
os.chdir(APP_DIR)

from app import create_app  # noqa: E402
from models import Todo  # noqa: E402

app = create_app()
with app.app_context():
    count = Todo.query.count()

if count:
    print(f"The table already has {count} todos, so seed.py was not run again.")
else:
    runpy.run_path(os.path.join(APP_DIR, "seed.py"), run_name="__main__")

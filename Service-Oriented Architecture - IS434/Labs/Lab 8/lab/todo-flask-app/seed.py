from app import create_app
from extensions import db
from models import Todo

app = create_app()
app.app_context().push()

# Sample todos
sample_todos = [
    Todo(title="Buy groceries", description="Milk, Bread, Eggs, Fruit", done=False),
    Todo(
        title="Read a book",
        description="Finish reading Flask documentation",
        done=False,
    ),
    Todo(title="Workout", description="30 minutes running", done=True),
    Todo(title="Call Alice", description="Discuss project status", done=False),
]

# Add to database
db.session.bulk_save_objects(sample_todos)
db.session.commit()

print("Sample todos added to the database.")

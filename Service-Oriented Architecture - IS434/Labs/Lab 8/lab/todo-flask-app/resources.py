from flask_restful import Resource, reqparse
from models import Todo
from extensions import db

parser = reqparse.RequestParser()
parser.add_argument("title", required=True, help="Title cannot be blank!")
parser.add_argument("description")
parser.add_argument("done", type=bool)


class TodoResource(Resource):
    def get(self, todo_id):
        todo = Todo.query.get_or_404(todo_id)
        return {
            "id": todo.id,
            "title": todo.title,
            "description": todo.description,
            "done": todo.done,
        }

    def put(self, todo_id):
        args = parser.parse_args()
        todo = Todo.query.get_or_404(todo_id)
        todo.title = args["title"]
        todo.description = args.get("description", todo.description)
        todo.done = args.get("done", todo.done)
        db.session.commit()
        return {"message": "Todo updated."}, 200

    def delete(self, todo_id):
        todo = Todo.query.get_or_404(todo_id)
        db.session.delete(todo)
        db.session.commit()
        return {"message": "Todo deleted."}, 204


class TodoListResource(Resource):
    def get(self):
        todos = Todo.query.all()
        return [
            {"id": t.id, "title": t.title, "description": t.description, "done": t.done}
            for t in todos
        ]

    def post(self):
        args = parser.parse_args()
        new_todo = Todo(
            title=args["title"],
            description=args.get("description"),
            done=args.get("done", False),
        )
        db.session.add(new_todo)
        db.session.commit()
        return {
            "message": "Todo created.",
            "todo": {
                "id": new_todo.id,
                "title": new_todo.title,
                "description": new_todo.description,
                "done": new_todo.done,
            },
        }, 201

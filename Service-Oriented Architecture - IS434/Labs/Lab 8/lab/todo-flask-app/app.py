from flask import Flask
from flask_cors import CORS
from extensions import db, migrate
from flask_restful import Api
from resources import TodoResource, TodoListResource
from config import Config


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    db.init_app(app)
    migrate.init_app(app, db)

    api = Api(app)
    api.add_resource(TodoListResource, "/todos")
    api.add_resource(TodoResource, "/todos/<int:todo_id>")

    CORS(app)  # This enables CORS for all routes by default

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True)

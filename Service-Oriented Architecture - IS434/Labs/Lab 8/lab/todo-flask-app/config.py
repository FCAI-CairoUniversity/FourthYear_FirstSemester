# config.py
import os


class Config:
    SQLALCHEMY_DATABASE_URI = os.getenv("DATABASE_URL", "sqlite:///todos.db")
    SQLALCHEMY_TRACK_MODIFICATIONS = False
# tells Flask‑SQLAlchemy not to track every object change and emit signals, 
# which reduces memory usage and removes the warning about this feature being deprecated 
# by default

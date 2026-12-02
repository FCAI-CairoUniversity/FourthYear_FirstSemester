# config.py
import os

#create your database on mysql [todos_db]
#CREATE USER '[username]'@'localhost' IDENTIFIED BY 'password';
#GRANT ALL PRIVILEGES ON todos_db.* TO 'new_user'@'localhost';

class Config:
    SQLALCHEMY_DATABASE_URI = "mysql://[username]:[password]@localhost:3306/todos_db"
    SQLALCHEMY_TRACK_MODIFICATIONS = False

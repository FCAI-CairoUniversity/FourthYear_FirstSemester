# Serves the todo-frontend folder on http://127.0.0.1:5500 (like VS Code Live Server).
import http.server
import os
import socketserver

FOLDER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "todo-frontend")


class Handler(http.server.SimpleHTTPRequestHandler):
    # Windows sometimes reports .js files as text/plain, which breaks <script type="module">
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map,
                      ".js": "text/javascript"}

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=FOLDER, **kwargs)


with socketserver.TCPServer(("127.0.0.1", 5500), Handler) as httpd:
    print("Open http://127.0.0.1:5500  (close this window to stop)")
    httpd.serve_forever()

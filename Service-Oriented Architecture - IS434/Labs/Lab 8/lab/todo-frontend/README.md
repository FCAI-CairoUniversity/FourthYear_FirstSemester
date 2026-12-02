***

# Todo App Frontend (HTML/CSS/JS)

A **simple web interface** for the Flask Todo API using pure HTML, CSS, and JavaScript.  
Clean separation between **API communication** and **UI logic** for maintainability and clarity.

## Features

- Fetch todos from a REST API
- Add new todos
- Mark todos as done/undone
- Delete todos
- Responsive, minimal UI
- Pure vanilla JS (no frameworks)
- API calls isolated in `scripts/api.js`

## Project Structure

```
/todo-frontend
  ├── index.html           # Main webpage
  ├── style.css            # Styles for the UI
  └── scripts/
        ├── script.js      # UI logic (renders todos, handles events)
        └── api.js         # Handles REST API communication
```

## Usage

1. **Clone or download the project.**
2. **Configure the API URL:**  
   Make sure the `API_URL` in `scripts/api.js` matches your Flask backend address (default: `http://localhost:5000/todos`).

3. **Run a local web server:**  
   Most browsers restrict JavaScript modules and fetch requests for local files.  
   Start a simple server (choose one):

   - **Python**
     ```bash
     python -m http.server 8000
     # then open http://localhost:8000 in your browser
     ```

   - **VSCode Live Server extension**
   - **Other dev web servers**

4. **Access the app** in your browser at `http://localhost:8000`.

5. **Ensure Flask backend is running** at the expected API URL.

## API Endpoints Consumed

| Method | Endpoint              | Description               |
| ------ | --------------------  | ------------------------- |
| GET    | /todos                | List all todos            |
| POST   | /todos                | Create a new todo         |
| PUT    | /todos/<todo_id>      | Update todo               |
| DELETE | /todos/<todo_id>      | Delete todo               |

## Customization

- Update CSS in `style.css` for branding and layout.
- Modify HTML in `index.html` for more fields or improved accessibility.
- Expand JS logic in `scripts/script.js` and `scripts/api.js` for additional features (search, tags, auth).

## Notes

- Update the `<script>` tag in `index.html`:
  ```html
  <script type="module" src="scripts/script.js"></script>
  ```
- If frontend and backend are served from different origins, ensure CORS is enabled in your Flask API.
- For production, consider bundling and minifying assets and serving via HTTPS.

***
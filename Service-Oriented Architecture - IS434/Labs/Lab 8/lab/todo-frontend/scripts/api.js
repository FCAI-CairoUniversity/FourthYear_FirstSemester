const API_URL = "http://localhost:5000/todos";

export async function getTodos() {
    const res = await fetch(API_URL);
    return await res.json();
}

export async function addTodo(title, description) {
    const res = await fetch(API_URL, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ title, description, done: false })
    });
    return await res.json();
}

export async function updateTodo(id, data) {
    const res = await fetch(`${API_URL}/${id}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(data)
    });
    return await res.json();
}

export async function deleteTodo(id) {
    await fetch(`${API_URL}/${id}`, { method: "DELETE" });
}

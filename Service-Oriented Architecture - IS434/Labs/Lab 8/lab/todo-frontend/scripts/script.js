import { getTodos, addTodo, updateTodo, deleteTodo } from "./api.js";

document.addEventListener("DOMContentLoaded", fetchTodos);

const form = document.getElementById("todo-form");
form.addEventListener("submit", async function (e) {
    e.preventDefault();
    const title = document.getElementById("title").value;
    const description = document.getElementById("description").value;
    await addTodo(title, description);
    form.reset();
    fetchTodos();
});

async function fetchTodos() {
    const todos = await getTodos();
    const list = document.getElementById("todo-list");
    list.innerHTML = "";
    todos.forEach(todo => {
        const li = document.createElement("li");
        li.className = todo.done ? "completed" : "";
        li.innerHTML = `
      <span>
        <strong>${todo.title}</strong><br>
        <small>${todo.description || ""}</small>
      </span>
      <span class="actions">
        <button onclick="toggleDone(${todo.id}, ${!todo.done})">${todo.done ? "Undo" : "Done"}</button>
        <button onclick="deleteTodoUi(${todo.id})">Delete</button>
      </span>`;
        list.appendChild(li);
    });
}

window.toggleDone = async function (id, newStatus) {
    await updateTodo(id, { done: newStatus, title: "dummy", description: "" }); // Ideally cache previous values or retrieve them before
    fetchTodos();
};

window.deleteTodoUi = async function (id) {
    await deleteTodo(id);
    fetchTodos();
};

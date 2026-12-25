const STORAGE_KEY = "tiny-todo-demo-v2";
const DEFAULT_TASKS = [
  { id: "seed-1", text: "给窗边的绿植浇水", done: false },
  { id: "seed-2", text: "读完 10 页书", done: false },
  { id: "seed-3", text: "把今天的小页面跑起来看看", done: false }
];

const form = document.querySelector("#todo-form");
const input = document.querySelector("#todo-input");
const list = document.querySelector("#todo-list");
const error = document.querySelector("#form-error");
const emptyState = document.querySelector("#empty-state");
const summary = document.querySelector("#summary");
const clearButton = document.querySelector("#clear-completed");
const today = document.querySelector("#today");
const year = document.querySelector("#year");

let tasks = loadTasks();

function loadTasks() {
  try {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (saved === null) return DEFAULT_TASKS.map((task) => ({ ...task }));
    const parsed = JSON.parse(saved);
    if (!Array.isArray(parsed)) return [];
    return parsed
      .filter((task) => task && typeof task.text === "string")
      .map((task) => ({ id: String(task.id), text: task.text, done: Boolean(task.done) }));
  } catch {
    return DEFAULT_TASKS.map((task) => ({ ...task }));
  }
}

function saveTasks() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(tasks));
  } catch {
    // 浏览器禁用存储时，页面本次打开期间仍然可以正常使用。
  }
}

function createId() {
  return `task-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 7)}`;
}

function makeTaskItem(task) {
  const item = document.createElement("li");
  item.className = "todo-item";
  item.dataset.id = task.id;
  item.classList.toggle("is-done", task.done);

  const label = document.createElement("label");
  const checkbox = document.createElement("input");
  checkbox.type = "checkbox";
  checkbox.checked = task.done;
  checkbox.className = "todo-check";
  checkbox.setAttribute("aria-label", `标记「${task.text}」为${task.done ? "未完成" : "已完成"}`);

  const text = document.createElement("span");
  text.className = "text";
  text.textContent = task.text;

  const remove = document.createElement("button");
  remove.type = "button";
  remove.className = "delete-button";
  remove.dataset.action = "delete";
  remove.setAttribute("aria-label", `删除「${task.text}」`);
  remove.textContent = "×";

  label.append(checkbox, text);
  item.append(label, remove);
  return item;
}

function updateSummary() {
  const done = tasks.filter((task) => task.done).length;
  const left = tasks.length - done;
  const total = tasks.length;

  if (total === 0) {
    summary.textContent = "还没有待办";
  } else if (left === 0) {
    summary.textContent = `今天的 ${total} 件小事全部完成`;
  } else {
    summary.textContent = `还有 ${left} 件待办 · 已完成 ${done} 件`;
  }

  clearButton.disabled = done === 0;
  emptyState.hidden = total !== 0;
  list.hidden = total === 0;
}

function render() {
  list.replaceChildren(...tasks.map(makeTaskItem));
  updateSummary();
}

function showError(message) {
  error.textContent = message;
  error.hidden = false;
}

form.addEventListener("submit", (event) => {
  event.preventDefault();
  const text = input.value.trim();

  if (!text) {
    showError("先写下一件小事再添加吧。");
    input.focus();
    return;
  }

  tasks.push({ id: createId(), text, done: false });
  input.value = "";
  error.hidden = true;
  saveTasks();
  render();
  input.focus();
});

input.addEventListener("input", () => {
  error.hidden = true;
});

list.addEventListener("change", (event) => {
  const checkbox = event.target.closest(".todo-check");
  if (!checkbox) return;

  const item = checkbox.closest(".todo-item");
  const task = tasks.find((entry) => entry.id === item.dataset.id);
  if (!task) return;

  task.done = checkbox.checked;
  item.classList.toggle("is-done", task.done);
  checkbox.setAttribute("aria-label", `标记「${task.text}」为${task.done ? "未完成" : "已完成"}`);
  saveTasks();
  updateSummary();
});

list.addEventListener("click", (event) => {
  const button = event.target.closest('[data-action="delete"]');
  if (!button) return;

  const item = button.closest(".todo-item");
  tasks = tasks.filter((task) => task.id !== item.dataset.id);
  saveTasks();
  render();
  input.focus();
});

clearButton.addEventListener("click", () => {
  tasks = tasks.filter((task) => !task.done);
  saveTasks();
  render();
  input.focus();
});

function showDate() {
  try {
    today.textContent = new Intl.DateTimeFormat("zh-CN", {
      month: "long",
      day: "numeric",
      weekday: "long"
    }).format(new Date());
  } catch {
    today.textContent = new Date().toLocaleDateString();
  }
  year.textContent = new Date().getFullYear();
}

showDate();
render();

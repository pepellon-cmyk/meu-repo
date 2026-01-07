#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/pepellon-cmyk/meu-repo.git"
BRANCH="todo-localstorage"
TMPDIR="$(mktemp -d)"

echo "Usando diretório temporário: $TMPDIR"
cd "$TMPDIR"

# Cria arquivos
cat > index.html <<'HTML'
<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>To‑Do List (Local Storage)</title>
  <link rel="stylesheet" href="styles.css" />
</head>
<body>
  <main class="app" aria-labelledby="app-title">
    <h1 id="app-title">To‑Do — Local Storage</h1>

    <form id="task-form" class="task-form" aria-label="Adicionar nova tarefa">
      <input id="task-input" type="text" placeholder="Adicione uma tarefa..." aria-label="Descrição da tarefa" required />
      <input id="task-date" type="date" aria-label="Data de vencimento (opcional)" />
      <select id="task-priority" aria-label="Prioridade">
        <option value="low">Baixa</option>
        <option value="medium" selected>Média</option>
        <option value="high">Alta</option>
      </select>
      <button type="submit" class="btn add">Adicionar</button>
    </form>

    <section class="controls" aria-label="Controles">
      <div class="filters" role="tablist" aria-label="Filtros de tarefas">
        <button class="filter active" data-filter="all" role="tab" aria-selected="true">Todas</button>
        <button class="filter" data-filter="active" role="tab" aria-selected="false">Ativas</button>
        <button class="filter" data-filter="completed" role="tab" aria-selected="false">Concluídas</button>
      </div>

      <div class="actions">
        <select id="sort-select" aria-label="Ordenar por">
          <option value="custom">Ordem</option>
          <option value="date-asc">Data ↑</option>
          <option value="date-desc">Data ↓</option>
          <option value="priority">Prioridade</option>
        </select>
        <button id="clear-completed" class="btn warn">Limpar concluídas</button>
      </div>
    </section>

    <section class="list-wrap" aria-live="polite">
      <ul id="task-list" class="task-list" aria-label="Lista de tarefas">
        <!-- itens gerados dinamicamente -->
      </ul>
    </section>

    <footer class="status">
      <span id="remaining">0</span> tarefa(s) restantes
    </footer>
  </main>

  <script src="script.js" defer></script>
</body>
</html>
HTML

# styles.css
cat > styles.css <<'CSS'
:root{
  --bg:#f6f8fa;
  --card:#ffffff;
  --accent:#0b79d0;
  --muted:#6b7280;
  --success:#16a34a;
  --danger:#ef4444;
  --radius:10px;
  font-family:Inter, ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial;
  color-scheme: light;
}

*{box-sizing:border-box}
html,body{height:100%}
body{
  margin:0;
  background:linear-gradient(180deg,#eef2f7 0%, #f6f8fa 100%);
  display:flex;
  align-items:center;
  justify-content:center;
  padding:24px;
  font-size:16px;
}

.app{
  width:100%;
  max-width:760px;
  background:var(--card);
  border-radius:var(--radius);
  box-shadow:0 8px 30px rgba(15,23,42,0.08);
  padding:20px;
}

h1{
  margin:0 0 12px 0;
  font-size:20px;
  color:#0f172a;
}

.task-form{
  display:flex;
  gap:8px;
  margin-bottom:12px;
  align-items:center;
}

.task-form input[type="text"]{
  flex:1;
  padding:10px 12px;
  border-radius:8px;
  border:1px solid #e6e9ef;
  outline:none;
  font-size:15px;
}

.task-form input[type="text"]:focus{box-shadow:0 0 0 3px rgba(11,121,208,0.12)}

.task-form input[type="date"],
.task-form select{
  padding:9px 10px;
  border-radius:8px;
  border:1px solid #e6e9ef;
  background:white;
  font-size:14px;
}

.btn{
  background:var(--accent);
  color:white;
  padding:10px 12px;
  border-radius:8px;
  border:none;
  cursor:pointer;
  font-weight:600;
}

.btn.warn{
  background:var(--danger);
  font-weight:600;
  padding:8px 10px;
}

.controls{
  display:flex;
  justify-content:space-between;
  align-items:center;
  gap:12px;
  margin-bottom:12px;
}

.filters{display:flex;gap:8px}
.filter{
  background:transparent;
  border:1px solid transparent;
  padding:8px 10px;
  border-radius:8px;
  cursor:pointer;
  color:var(--muted);
}
.filter.active{
  background:linear-gradient(90deg,var(--accent),#1181c8);
  color:white;
  border:0;
}

.task-list{list-style:none;padding:0;margin:0;display:flex;flex-direction:column;gap:8px;min-height:80px}

.task{
  display:flex;
  gap:12px;
  align-items:center;
  padding:12px;
  border-radius:10px;
  background:linear-gradient(180deg, #ffffff, #fbfdff);
  border:1px solid #eef2f6;
  box-shadow:0 2px 6px rgba(15,23,42,0.03);
}

.task.dragging{opacity:0.6}

.checkbox{
  width:20px;height:20px;border-radius:6px;border:2px solid #d1d5db;display:inline-grid;place-items:center;cursor:pointer;
}
.checkbox.completed{background:var(--success);border-color:var(--success);color:white}

.task-main{flex:1;display:flex;flex-direction:column;gap:4px;min-width:0}
.task-title{font-weight:600;color:#0f172a;word-break:break-word}
.task-title.completed{color:var(--muted);text-decoration:line-through;font-weight:500}
.task-meta{font-size:13px;color:var(--muted);display:flex;gap:10px;align-items:center;flex-wrap:wrap}
.priority{
  padding:4px 8px;border-radius:999px;font-size:12px;
}
.priority.low{background:#ecfeff;color:#036b60}
.priority.medium{background:#fff7ed;color:#92400e}
.priority.high{background:#fff1f2;color:#9f1239}

.task-actions{display:flex;gap:8px;align-items:center}
.icon-btn{background:transparent;border:1px solid transparent;padding:6px;border-radius:8px;cursor:pointer;color:var(--muted)}
.icon-btn:hover{background:#f3f4f6}

.status{margin-top:12px;color:var(--muted);font-size:14px;text-align:right}

@media (max-width:560px){
  .task-form{flex-direction:column;align-items:stretch}
  .controls{flex-direction:column;align-items:stretch;gap:8px}
  .actions{display:flex;justify-content:space-between;align-items:center}
}
CSS

# script.js
cat > script.js <<'JS'
// To‑Do list with LocalStorage, filtering, editing & drag/drop reordering
(() => {
  const STORAGE_KEY = 'todo.tasks.v1'

  // DOM refs
  const form = document.getElementById('task-form')
  const input = document.getElementById('task-input')
  const dateInput = document.getElementById('task-date')
  const prioritySelect = document.getElementById('task-priority')
  const list = document.getElementById('task-list')
  const remaining = document.getElementById('remaining')
  const filters = document.querySelectorAll('.filter')
  const clearBtn = document.getElementById('clear-completed')
  const sortSelect = document.getElementById('sort-select')

  let tasks = []
  let currentFilter = 'all' // all | active | completed
  let dragSrcId = null

  // Helpers
  const uid = () => Date.now().toString(36) + Math.random().toString(36).slice(2,8)

  function save() {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(tasks))
  }

  function load() {
    const raw = localStorage.getItem(STORAGE_KEY)
    tasks = raw ? JSON.parse(raw) : []
  }

  function formatDate(d) {
    if (!d) return ''
    const dt = new Date(d)
    if (isNaN(dt)) return ''
    return dt.toLocaleDateString()
  }

  function comparePriority(a,b){
    const map = { high:3, medium:2, low:1 }
    return (map[b.priority] || 0) - (map[a.priority] || 0)
  }

  // Render
  function render() {
    // apply filter
    let items = tasks.slice()

    // sorting
    const sortBy = sortSelect.value
    if (sortBy === 'date-asc') items.sort((a,b) => (a.due||'').localeCompare(b.due||''))
    else if (sortBy === 'date-desc') items.sort((a,b) => (b.due||'').localeCompare(a.due||''))
    else if (sortBy === 'priority') items.sort(comparePriority)
    // otherwise 'custom' keeps insertion/reorder order

    if (currentFilter === 'active') items = items.filter(t => !t.completed)
    else if (currentFilter === 'completed') items = items.filter(t => t.completed)

    list.innerHTML = ''
    for (const t of items) {
      const li = document.createElement('li')
      li.className = 'task'
      li.draggable = true
      li.dataset.id = t.id
      if (t.dragging) li.classList.add('dragging')

      // checkbox
      const cb = document.createElement('button')
      cb.className = 'checkbox' + (t.completed ? ' completed' : '')
      cb.setAttribute('aria-label', t.completed ? 'Marcar como não concluída' : 'Marcar como concluída')
      cb.title = cb.getAttribute('aria-label')
      cb.addEventListener('click', () => toggleComplete(t.id))
      cb.innerHTML = t.completed ? '✓' : ''
      li.appendChild(cb)

      // main content
      const main = document.createElement('div')
      main.className = 'task-main'

      const title = document.createElement('div')
      title.className = 'task-title' + (t.completed ? ' completed' : '')
      title.textContent = t.text
      title.tabIndex = 0
      // double click or Enter to edit
      title.addEventListener('dblclick', () => startEdit(t.id))
      title.addEventListener('keydown', (e) => {
        if (e.key === 'Enter') startEdit(t.id)
      })
      main.appendChild(title)

      const meta = document.createElement('div')
      meta.className = 'task-meta'
      if (t.due) {
        const dspan = document.createElement('span')
        dspan.textContent = 'Vence: ' + formatDate(t.due)
        meta.appendChild(dspan)
      }
      const pspan = document.createElement('span')
      pspan.className = 'priority ' + (t.priority || 'medium')
      pspan.textContent = (t.priority || 'medium').replace(/^[a-z]/, s => s.toUpperCase())
      meta.appendChild(pspan)
      main.appendChild(meta)
      li.appendChild(main)

      // actions
      const actions = document.createElement('div')
      actions.className = 'task-actions'

      const editBtn = document.createElement('button')
      editBtn.className = 'icon-btn'
      editBtn.title = 'Editar'
      editBtn.ariaLabel = 'Editar tarefa'
      editBtn.innerHTML = '✎'
      editBtn.addEventListener('click', () => startEdit(t.id))
      actions.appendChild(editBtn)

      const delBtn = document.createElement('button')
      delBtn.className = 'icon-btn'
      delBtn.title = 'Excluir'
      delBtn.ariaLabel = 'Excluir tarefa'
      delBtn.innerHTML = '🗑'
      delBtn.addEventListener('click', () => deleteTask(t.id))
      actions.appendChild(delBtn)

      li.appendChild(actions)

      // drag & drop handlers
      li.addEventListener('dragstart', (e) => {
        dragSrcId = t.id
        li.classList.add('dragging')
        e.dataTransfer.effectAllowed = 'move'
      })
      li.addEventListener('dragend', () => {
        dragSrcId = null
        render() // to remove dragging class
      })
      li.addEventListener('dragover', (e) => {
        e.preventDefault()
        e.dataTransfer.dropEffect = 'move'
      })
      li.addEventListener('drop', (e) => {
        e.preventDefault()
        const dstId = t.id
        if (!dragSrcId || dragSrcId === dstId) return
        reorder(dragSrcId, dstId)
      })

      list.appendChild(li)
    }

    // remaining count
    const rem = tasks.filter(t => !t.completed).length
    remaining.textContent = rem
  }

  // CRUD
  function addTask(text, due, priority) {
    const task = {
      id: uid(),
      text: text.trim(),
      due: due || '',
      priority: priority || 'medium',
      completed: false,
      createdAt: new Date().toISOString()
    }
    tasks.push(task)
    save()
    render()
  }

  function toggleComplete(id) {
    const t = tasks.find(x => x.id === id)
    if (!t) return
    t.completed = !t.completed
    save()
    render()
  }

  function deleteTask(id) {
    tasks = tasks.filter(x => x.id !== id)
    save()
    render()
  }

  function startEdit(id) {
    const t = tasks.find(x => x.id === id)
    if (!t) return
    // open inline edit UI (simple prompt to keep code small)
    const newText = prompt('Editar tarefa:', t.text)
    if (newText === null) return // cancelled
    const newDate = prompt('Data de vencimento (YYYY-MM-DD) — deixe vazio para remover:', t.due || '')
    if (newDate === null) return
    const newPriority = prompt('Prioridade (low, medium, high):', t.priority || 'medium')
    if (newPriority === null) return

    t.text = newText.trim() || t.text
    t.due = newDate.trim() || ''
    t.priority = ['low','medium','high'].includes(newPriority) ? newPriority : t.priority
    save()
    render()
  }

  function clearCompleted() {
    tasks = tasks.filter(t => !t.completed)
    save()
    render()
  }

  function setFilter(f) {
    currentFilter = f
    filters.forEach(btn => {
      btn.classList.toggle('active', btn.dataset.filter === f)
      btn.setAttribute('aria-selected', btn.dataset.filter === f ? 'true' : 'false')
    })
    render()
  }

  function reorder(srcId, dstId) {
    const srcIdx = tasks.findIndex(t => t.id === srcId)
    const dstIdx = tasks.findIndex(t => t.id === dstId)
    if (srcIdx === -1 || dstIdx === -1) return
    const [item] = tasks.splice(srcIdx,1)
    tasks.splice(dstIdx,0,item)
    save()
    render()
  }

  // Event bindings
  form.addEventListener('submit', (e) => {
    e.preventDefault()
    const text = input.value.trim()
    if (!text) return
    addTask(text, dateInput.value || '', prioritySelect.value)
    form.reset()
    input.focus()
  })

  filters.forEach(btn => {
    btn.addEventListener('click', () => setFilter(btn.dataset.filter))
  })

  clearBtn.addEventListener('click', () => {
    if (confirm('Remover todas as tarefas concluídas?')) clearCompleted()
  })

  sortSelect.addEventListener('change', render)

  // keyboard: support Delete key when a task is focused to delete
  list.addEventListener('keydown', (e) => {
    const li = e.target.closest('.task')
    if (!li) return
    const id = li.dataset.id
    if (e.key === 'Delete') deleteTask(id)
    if (e.key === 'Enter') startEdit(id)
  })

  // initialization
  load()
  render()

  // expose for debugging (optional)
  window.__todo = { tasks, load, save, render }
})()
JS

# README.md
cat > README.md <<'MD'
# To‑Do List (Local Storage)

Aplicação To‑Do simples que salva as tarefas no localStorage do navegador.

Funcionalidades:
- Adicionar tarefa (texto, data de vencimento, prioridade)
- Marcar como concluída / desmarcar
- Editar (via prompt)
- Excluir tarefa
- Filtrar: Todas / Ativas / Concluídas
- Limpar todas as concluídas
- Ordenar por data/prioridade ou manter ordem customizada
- Reordenar tarefas por drag & drop (a ordem é salva)
- A aplicação persiste usando `localStorage` com a chave `todo.tasks.v1`

Como executar:
1. Salve os arquivos `index.html`, `styles.css` e `script.js` no mesmo diretório.
2. Abra `index.html` em um navegador moderno (Chrome, Firefox, Edge, Safari).
3. As tarefas serão salvas automaticamente no localStorage.

Observações e melhorias possíveis:
- Trocar edição por um modal ou formulário inline mais amigável (atualmente usa prompt para manter o exemplo simples).
- Adicionar autenticação / sincronização com backend.
- Adicionar backup/export/import (JSON).
- Melhorar acessibilidade para leitores de tela e suporte total a teclado.

Chave do localStorage: `todo.tasks.v1`
MD

# Git operations
echo "Preparando repositório git local..."
git init
git checkout -b "$BRANCH"
git add index.html styles.css script.js README.md
git commit -m "Add To-Do app with localStorage"
echo "Conectando ao remoto: $REPO_URL"
git remote add origin "$REPO_URL"
echo "Enviando branch $BRANCH para origin..."
git push -u origin "$BRANCH"

echo "Pronto. Branch '$BRANCH' enviada para $REPO_URL"
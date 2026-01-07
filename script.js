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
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
---
name: new-page
description: Procedimento para criar uma nova página/tela no frontend (rota, componentes, dados, testes). Use ao adicionar telas ou fluxos de UI.
---

# Nova página

Siga `frontend/CLAUDE.md` e `docs/conventions/frontend.md`. Nomes de arquivo e extensões seguem a convenção da stack (ADR-0001).

## Passos
1. **Dados**: confirme que as consultas e mutações existem em `src/features/<feature>/api`. Se não existirem, crie-as com o client do serviço responsável (o endpoint pode exigir a skill `new-endpoint`).
2. **Página** em `src/features/<feature>/pages/`:
   - trate os 4 estados: carregando, erro (mensagem útil + tentar de novo), vazio e sucesso
   - formulários: validação no cliente espelhando a do backend; mostre os erros de validação da API ao lado de cada campo
   - use componentes de `shared/ui` antes de criar novos
3. **Rota** no arquivo de rotas de `src/app/` (carregamento sob demanda para páginas grandes, se a stack permitir). Adicione link na navegação, se aplicável.
4. **Testes de componente**, ao lado da página, com a API simulada:
   - renderiza os dados da API
   - estado de erro (API simulada devolvendo 500)
   - interação principal (preencher, enviar, ver resultado)
5. **E2E** em `e2e/` se a tela cobre um critério de aceite crítico.
6. **Verifique visualmente**: com o frontend rodando (comando no `CLAUDE.md`), use o MCP de navegador para abrir a página, tirar capturas em desktop (1280px) e celular (390px) e conferir que o console não tem erros.

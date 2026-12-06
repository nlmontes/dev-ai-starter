# Convenções de API REST

## Rotas
- Prefixo versionado: `/api/v1/...`
- Recursos no plural, kebab-case: `/api/v1/time-slots`
- Sub-recursos só para relação forte: `/api/v1/doctors/{doctorId}/time-slots`
- Ações que não são CRUD: verbo como sub-rota POST: `/api/v1/appointments/{id}/cancel`

## Métodos e status
| Operação | Método | Sucesso | Erros comuns |
|---|---|---|---|
| Listar | GET /recursos | 200 | 400 (filtro inválido) |
| Detalhar | GET /recursos/{id} | 200 | 404 |
| Criar | POST /recursos | 201 + `Location` | 400, 409 (conflito) |
| Atualizar total | PUT /recursos/{id} | 200 | 400, 404, 409 |
| Atualizar parcial | PATCH /recursos/{id} | 200 | 400, 404 |
| Remover | DELETE /recursos/{id} | 204 | 404 |
| Regra de negócio violada | — | — | 422 |
| Não autenticado / sem permissão | — | — | 401 / 403 |

## JSON
- Campos em camelCase. Datas em ISO-8601 UTC (`2026-12-03T13:45:00Z`). Dinheiro como string decimal ou inteiro em centavos (definir em ADR, nunca ponto flutuante).
- Enums em `UPPER_SNAKE_CASE`.
- Não retorne `null` em listas: use `[]`.

## Paginação
Request: `?page=0&size=20&sort=createdAt,desc`

Response:
```json
{ "content": [ ... ], "page": 0, "size": 20, "totalElements": 135, "totalPages": 7 }
```
(Use a resposta paginada de `platform` (`paging`). Não exponha o tipo de página da biblioteca de dados diretamente.)

## Erros: ProblemDetail (RFC 9457)
```json
{
  "type": "https://api.exemplo.com/errors/validation",
  "title": "Dados inválidos",
  "status": 400,
  "detail": "Um ou mais campos são inválidos.",
  "instance": "/api/v1/appointments",
  "errors": { "customerEmail": "deve ser um e-mail válido" }
}
```
- `errors` (mapa campo → mensagem) só em validação.
- O front exibe `detail` para erros gerais e `errors[campo]` ao lado de cada campo.
- Nunca vazar rastreamento de pilha, SQL ou nomes internos de código.

## Serviços e prefixos
- Cada prefixo de recurso pertence a **um único serviço** (tabela em `docs/architecture/overview.md`). Em desenvolvimento, o servidor do frontend encaminha por prefixo; em produção, o gateway.
- Os DTOs de request/response ficam em `presentation/<agregado>/dto` do serviço. Nunca serialize agregados nem modelos de persistência.
- Os erros saem pelo tradutor de `platform` (`error`): não encontrado → 404, conflito → 409, regra de negócio → 422, validação → 400.

## Contrato
- Cada serviço publica o seu contrato em [FORMATO DO CONTRATO], num endereço padronizado. O frontend gera os tipos/clients de todos de uma vez (comando no `CLAUDE.md`), um conjunto por serviço.
- Mudança que quebra o contrato (remover campo, mudar tipo) exige combinar antes; preferir adicionar campos.

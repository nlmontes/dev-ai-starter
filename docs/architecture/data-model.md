# Modelo de dados

> Atualizado a cada migration (skill /db-migration).
> Fonte da verdade: a pasta de migrations de cada serviço (`backend/services/<servico>/[pasta de migrations]`).
> Banco: [BANCO DE DADOS]. **Um esquema por serviço.** Um serviço nunca lê nem cria chave estrangeira para o esquema de outro:
> referências entre serviços são só o identificador (ex.: `patient_id`), sem chave estrangeira.
> Enquanto as migrations não existirem, este documento descreve o modelo **planejado, ainda não executado**.

## Esquema `[servico]`

```mermaid
erDiagram
  TABELA_EXEMPLO {
    id id PK
    id tenant_id "se multi-tenant"
    id outro_servico_id "referência sem FK"
    texto status
    datahora created_at
    datahora updated_at
  }
```

### [tabela]
| Coluna | Tipo (conceitual) | Regras |
|---|---|---|
| id | identificador | chave primária |
| tenant_id *(se multi-tenant)* | identificador | obrigatório, indexado |
| [outro_servico]_id | identificador | obrigatório; referência a outro serviço, **sem chave estrangeira** |
| status | texto | obrigatório; valores permitidos restritos por constraint |
| [campo pessoal] | ... | **dado pessoal (LGPD)** |
| created_at / updated_at | data e hora (UTC) | auditoria (base de persistência da platform) |

Índices e constraints:
- `ix_[tabela]_tenant` (tenant_id), se multi-tenant
- `uq_[tabela]_[regra]`: único (parcial, se o banco suportar) que garante uma invariante do domínio. **Cite o `INV-xx`** que ele reforça (ex.: "um médico não tem duas consultas ativas no mesmo horário" → INV-01 de scheduling).

> Tipos concretos de coluna seguem o banco escolhido (ADR-0001). Aqui, o importante é o significado, as restrições e de qual invariante cada uma vem.

## Esquema `[outro serviço]`
...

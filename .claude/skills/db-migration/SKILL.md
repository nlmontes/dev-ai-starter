---
name: db-migration
description: Procedimento para alterar o esquema de dados de um serviço com migrations versionadas e manter o modelo de persistência (infrastructure), o adapter e a documentação em sincronia. Use para qualquer mudança de tabela, coluna, índice ou constraint.
---

# Migration versionada (por serviço)

Ferramenta de migration e banco: ADR-0001. Pasta de migrations e convenção de nome: as da ferramenta escolhida, dentro de cada serviço (`backend/services/<servico>/[pasta de migrations]`).

## Regras
- Cada serviço tem **seu esquema e suas migrations**.
- Migrations já commitadas são **imutáveis** (o hook guard-files bloqueia a edição, conforme `MIGRATIONS_GLOB` em `.claude/harness.env`). Corrigir = nova migration.
- Numeração: a próxima versão **daquele serviço** (confira as existentes antes de criar).
- Uma mudança lógica por migration.
- Tabelas e colunas em `snake_case`, tabelas no plural (a menos que o ADR diga outra coisa).
- Toda tabela de negócio tem `created_at` e `updated_at` (data e hora em UTC) e, **se o projeto for multi-tenant**, `tenant_id` obrigatório e indexado.
- Nunca crie chave estrangeira para tabela de outro serviço (outro esquema). Guarde só o identificador.
- Invariantes do domínio que o banco consegue garantir viram constraint (único, check, índice único parcial), além da validação no domínio. Cite o `INV-xx` no `data-model.md`.
- Constraints com nome explícito (ex.: `uq_appointments_doctor_slot`, `ck_appointments_status`).
- Mudanças destrutivas (remover, renomear, tornar obrigatória uma coluna com dados) seguem expandir/contrair: adicionar → migrar dados → remover numa migration posterior. Pergunte antes.

## Passos
1. Escreva a migration na pasta do serviço.
2. Ajuste o modelo de persistência em `infrastructure/persistence/<agregado>/` (a validação do mapeamento ao subir acusa divergência) e o mapeamento modelo ↔ agregado no adapter.
3. **O domínio só muda se a regra de negócio mudou.** Uma coluna técnica não exige mexer no agregado.
4. Para conferir o esquema real, consulte o banco local em modo somente leitura.
5. Rode o teste de integração do adapter: as migrations são aplicadas no banco descartável do teste.
6. Atualize `docs/architecture/data-model.md` na seção do esquema do serviço.

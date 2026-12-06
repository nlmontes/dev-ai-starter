# NEG-NNN: [Nome da feature]

- **Tipo**: Negocial · **Status**: Rascunho | Aprovada | Implementada
- **Autor**: [humano] + IA · **Data**: AAAA-MM-DD
- **Item do PRD**: [PRD 2: Agendar consulta]
- **Depende de**: [FND-001, FND-003, NEG-001] (todas precisam estar `Implementada` antes do `/plan`)

> Uma spec negocial descreve **o quê** e **por quê**, na linguagem do negócio (termos do glossário).
> **Não contém arquitetura:** nada de serviços, sistemas, classes, tabelas ou endpoints. Isso é decidido no plan.
> A feature **não tem serviço dono**: ela referencia regras do domínio (cada regra tem um único responsável, registrado em `docs/domain/<servico>.md`) e define só as regras que são dela.
>
> Onde fica cada requisito de negócio:
> - capacidade do sistema ("o sistema deve permitir...") → **PRD**
> - regra que vale sempre, para qualquer feature → **domínio** (`INV-xx`)
> - regra que vale só para esta funcionalidade, fluxo ou tela → **esta spec** (`RN-xx`)

## Contexto e problema
[Qual dor ou oportunidade. Por que agora.]

## Usuários afetados
[Perfis e permissões relevantes.]

## User stories
- Como [perfil], quero [ação], para [benefício].

## Fluxos
### Principal
1. ...
### Alternativos e de erro
- ...

## Regras de domínio referenciadas
Regras permanentes que esta feature respeita. **Referencie, não redefina.** O domínio de cada uma precisa estar `Aprovado`.

| Regra | Resumo | Fonte |
|---|---|---|
| INV-01 | [um médico não tem duas consultas ativas no mesmo horário] | `docs/domain/[scheduling].md` |
| INV-03 | [paciente inativo não pode ser agendado] | `docs/domain/[patients].md` |

## Regras novas para o domínio
Regras permanentes que surgiram nesta feature e ainda **não** estão em nenhum domínio. Cada uma precisa ir para o domínio responsável (via `/domain <servico> detalhar`) antes da aprovação desta spec.
- [Ex.: "uma consulta paga só é confirmada após a aprovação do pagamento" → candidata ao domínio de scheduling]

## Regras de negócio específicas desta feature
- RN-01: ...
- RN-02: ...

## Capacidades de outros sistemas (em termos de negócio)
O que a feature precisa que **outra área ou sistema** faça, descrito em linguagem de negócio. Ex.: "o pagamento é processado pelo financeiro e a confirmação volta em até 1 minuto". Vazio se não houver.
- ...

## Critérios de aceite
- **CA-01**: Dado [contexto], quando [ação], então [resultado observável].
- **CA-02**: ...
- **CA-03** (erro): Dado ..., quando ..., então é exibida a mensagem "..." e nada é salvo.

## Critério de ponta a ponta
- **CA-E2E**: [o fluxo principal, percorrido no navegador do início ao fim, com o resultado esperado]

## Requisitos não funcionais
[Desempenho, segurança/permissões, acessibilidade, auditoria, LGPD... Só os relevantes.]

## Fora de escopo
- ...

## Questões em aberto
- [ ] ...

# FND-NNN: [Nome da garantia técnica]

- **Tipo**: Fundação · **Status**: Rascunho | Aprovada | Implementada
- **Autor**: [humano] + IA · **Data**: AAAA-MM-DD
- **ADRs que motivam**: [ADR-0002, ...] (todos com status `Aceita`)
- **Depende de**: [FND-xxx (`Implementada`) | —]
- **Features que dependem desta** (mínimo duas, atuais ou previstas): [NEG-xxx, ...]

> Uma spec de fundação descreve uma **garantia técnica transversal** que várias features vão assumir.
> O corpo é **neutro**: sem nome de produto, sem regra de negócio. Use termos técnicos genéricos
> ("tenant", "serviço", "camada"). O que é deste projeto fica só na seção **Vinculação ao projeto**.
> Assim o corpo pode virar modelo reutilizável em outros projetos.

## Contexto
[Que risco ou necessidade técnica esta fundação resolve. Por que precisa existir antes das features.]

## Garantias
O que o sistema passa a garantir, sempre, para todo serviço e toda feature.
- **G-01**: [Ex.: Nenhuma operação lê ou grava dados sem um tenant definido.]
- **G-02**: ...

## Regras técnicas
Como as garantias são obtidas, em nível de arquitetura (sem detalhar classes; isso é do plan).
- **RT-01**: [Ex.: O tenant da requisição é resolvido pelo módulo de build técnico compartilhado; os serviços não o recebem por parâmetro do cliente.]
- **RT-02**: ...

## Critérios técnicos de aceite
Cada critério vira **um teste automatizado que roda no CI**. Se não dá para automatizar, não é critério desta spec.
- **CA-T01** (G-01): Dado [estado], quando [ação], então [resultado verificável].
- **CA-T02** (G-01): Dado ..., quando ..., então ... *(caso negativo: o teste prova que a violação é barrada)*
- **CA-T03** (G-02): ...

## Fora de escopo
- ...

## Dependências novas previstas
Bibliotecas ou ferramentas que o plan terá de pedir. **Não são adicionadas aqui**; a aprovação acontece no `/plan`.
- [Ex.: ferramenta de teste de arquitetura; banco descartável para testes de integração]

## Vinculação ao projeto
O que é específico deste projeto: nomes, serviços, módulos de build, exceções justificadas.
- [Ex.: tenant = clínica (`TenantId` em `platform`); serviço onde a garantia é provada primeiro: `scheduling`]
- [Ex.: exceção: a tabela de cadastro dos tenants não tem `tenant_id`, por ser o cadastro dos próprios tenants]

## Questões em aberto
- [ ] ...

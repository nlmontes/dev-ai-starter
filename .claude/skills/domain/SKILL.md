---
name: domain
description: Cria ou aprofunda a especificação de domínio de um serviço em docs/domain/ (responsabilidade, agregados, invariantes, ciclo de vida, fronteiras) e mantém o glossário. Use na Fase 0 para esboçar os serviços, e antes da primeira feature de um serviço ou agregado para detalhá-lo.
argument-hint: "<servico> [esboco|detalhar] [agregado]  (sem argumentos: esboça todos os serviços do overview)"
---

# Spec de domínio (nível 2)

Pedido: $ARGUMENTS

Um documento de domínio descreve **regras de negócio**, não código. Cada serviço do backend é um contexto de negócio e tem um arquivo `docs/domain/<servico>.md`, com uma seção por agregado. Nada de classes, DTOs ou endpoints aqui: isso é do `plan.md` de cada feature.

Ligação com a arquitetura (onion): as invariantes descritas aqui viram **métodos de negócio dos agregados na camada `domain`** do serviço (sem framework), com testes puros. Quando o banco puder reforçar a regra (unique, check, índice parcial), registre isso também.

## Modo esboço (Fase 0, ou sem argumentos)
1. Leia `docs/product/vision.md`, `docs/product/prd.md` e `docs/architecture/overview.md` (tabela de serviços).
2. Para cada serviço (ou só o pedido), crie `docs/domain/<servico>.md` a partir de `docs/domain/_template.md`, com **no máximo uma página**:
   - responsabilidade e o que NÃO é responsabilidade
   - agregados principais (nome, descrição, o que cada um controla)
   - as 2 a 5 invariantes mais importantes que você consegue tirar do PRD
   - fronteiras com os outros serviços (o que cada um pode pedir ao outro, por API ou evento)
   - status: **Esboço**
3. Crie ou atualize `docs/domain/glossary.md` com os termos de negócio, o nome no código e o serviço responsável. Aponte termos ambíguos e pergunte qual significado vale.
4. Verifique a consistência entre serviços:
   - dois serviços responsáveis pelo mesmo conceito?
   - dependência circular entre serviços?
   - algum agregado grande demais (controla coisas que mudam de forma independente)?
   - alguma regra de negócio que alguém queira colocar em `platform`? (proibido: platform é só técnica)
   Aponte os problemas e sugira como resolver. Se a tabela de serviços do overview precisar mudar, proponha a mudança.
5. Pergunte ao usuário sobre o que for incerto (no máximo 5 perguntas por vez). Não invente regras: marque como "Questões em aberto".

## Modo detalhar (antes da primeira feature que usa as regras do serviço, ou para um agregado novo)
1. Leia o esboço, o glossário, as specs que tocam o serviço e o código existente da camada `domain` dele (se houver).
2. Entreviste o usuário sobre:
   - estados e transições: quem pode, quando, o que acontece com o que depende disso
   - invariantes: o que nunca pode acontecer, casos limite, concorrência (duas pessoas ao mesmo tempo)
   - números e prazos (limites, tolerâncias, janelas de tempo) e se variam por clínica
3. Complete a seção do agregado: diagrama de estados em Mermaid, tabela de transições com o **método de negócio** correspondente, e invariantes numeradas (INV-xx) dizendo **onde cada uma é garantida** (agregado, application consultando a porta, constraint no banco, ou combinação).
4. Atualize o glossário. O status só vira **Aprovado** quando o usuário aprovar (passo final). Specs negociais exigem domínio `Aprovado`.
5. Se o modelo de dados for afetado, atualize `docs/architecture/data-model.md` na seção do schema do serviço (só a documentação; as migrations vêm no `/implement`).

Em ambos os modos: mostre um resumo do que mudou, as questões em aberto, e **pare para aprovação**. No modo detalhar, quando o usuário aprovar, mude o status para `Aprovado`.

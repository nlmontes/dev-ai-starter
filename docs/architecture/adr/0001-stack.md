# ADR-0001: Stack do projeto

- **Status**: Proposta *(preenchida na Etapa 0; mude para Aceita quando aprovar)*
- **Data**: [AAAA-MM-DD]

## Contexto
[Restrições que pesam na escolha: experiência do time, contratação, infraestrutura existente, requisitos de desempenho, licenças, padrões da empresa. Inclua também: a stack precisa ser bem conhecida pela IA (muitos exemplos públicos e documentação estável) e precisa ter ferramentas para cada tipo de teste da pirâmide em `docs/conventions/testing.md`.]

## Decisão
| Área | Escolha | Observação |
|---|---|---|
| Frontend: linguagem e framework de UI | [ ] | |
| Frontend: roteamento e camada de dados do servidor | [ ] | |
| Frontend: testes de componente e simulação da API | [ ] | |
| E2E no navegador | [ ] | |
| Backend: linguagem e framework | [ ] | |
| Backend: ferramenta de build (com suporte a vários módulos) | [ ] | precisa suportar `platform` + um módulo por serviço |
| Backend: acesso a dados | [ ] | |
| Backend: testes unitários, mocks e testes de integração com banco descartável | [ ] | |
| Backend: teste de arquitetura | [ ] | verifica a regra de dependência do ADR-0002 |
| Backend: formatação e lint | [ ] | |
| Banco de dados | [ ] | precisa suportar um esquema por serviço |
| Migrations versionadas | [ ] | |
| Contrato de API e gerador de client para o frontend | [ ] | |
| Ambiente local (banco e dependências) | [ ] | |
| Integração contínua | [ ] | |

## Alternativas consideradas
- **[Alternativa A]**: prós / contras / por que não.
- **[Alternativa B]**: ...

## Consequências
- Comandos da stack registrados na seção "Comandos" do `CLAUDE.md` e em `.claude/harness.env` (usado pelos hooks).
- Comandos de rotina da stack liberados em `.claude/settings.json` ("allow"); instalação de dependências em "ask".
- `docs/conventions/` ganha exemplos reais na Etapa 11.
- [Outras consequências: o que fica mais fácil, o que fica mais difícil.]

# Convenções de testes

As ferramentas de teste da stack estão no ADR-0001 e os comandos no `CLAUDE.md`. Aqui ficam as regras, que não dependem de ferramenta.

## Pirâmide
| Camada | Tipo de teste | Cobre | Quando roda |
|---|---|---|---|
| **domain** | unitário puro, sem framework e sem mocks | invariantes e transições dos agregados | testes rápidos (hook de Stop) |
| **application** | unitário com as portas substituídas por mocks ou fakes | orquestração dos casos de uso, conflitos, contexto de tenant | testes rápidos |
| **presentation** | teste da camada HTTP | status, corpo, validação, mapeamento de erros | testes rápidos |
| **infrastructure** | integração com banco real descartável | adapters, consultas, migrations, filtro por tenant, integrações com outros serviços | testes de integração (`/implement` e CI) |
| **arquitetura** | teste de arquitetura | regra de dependência entre camadas, domínio sem framework | testes rápidos |
| **componente (frontend)** | teste de componente com a API simulada | comportamento de telas e da camada de dados | testes rápidos |
| **e2e** | navegador, com backend real | fluxos críticos e o `CA-E2E` da spec | `/implement` e CI |

## Regras
- Todo critério da spec (`CA-xx`, `CA-Txx`, `CA-E2E`) tem pelo menos um teste, e o nome do teste referencia o critério (ex.: `paciente_nao_cancela_com_menos_de_24h_CA03`).
- Teste comportamento, não implementação: no frontend, buscar por papel e rótulo; no backend, verificar resultado, não chamadas internas (mock só nas bordas).
- Dado / Quando / Então visível na estrutura do teste.
- Regra de negócio se testa no **domain**, não no controller nem no teste de integração. As camadas externas testam só o que é delas.
- Se o projeto for multi-tenant, todo adapter de persistência tem um teste de integração provando que **não vaza dados de outro tenant**.
- Toda integração com outro serviço ou sistema externo tem teste do adapter para: sucesso, tempo esgotado e indisponível.
- O "agora" vem de um relógio injetado; nos testes, use um relógio fixo.
- Dados de teste via fábricas (`umaConsultaAgendada()`), não blocos grandes de dados colados.
- Testes independentes entre si e da ordem. Integração limpa o banco entre testes.
- **Nunca** desativar, pular, apagar ou afrouxar um teste para "passar". Se o teste está errado, explique e corrija com aprovação.

## Exemplos (pseudocódigo; troque por código real na Etapa 11)
```
# domain: teste puro
teste paciente_nao_cancela_com_menos_de_24h_CA03
  dado agora = 2026-12-10 10:00 e uma consulta para daqui a 5h
  quando o paciente cancela
  então falha com RegraDeNegocio contendo "24h"
```

```
# application: porta substituída
teste recusa_agendamento_quando_medico_ja_tem_consulta_CA02
  dado o repositório responde que o médico já tem consulta ativa no horário
  quando agendar(paciente 10, médico 20, amanhã)
  então falha com Conflito e nada é salvo
```

```
# presentation: camada HTTP
teste retorna_404_quando_consulta_nao_existe_CA04
  dado o application service falha com AppointmentNaoEncontrado(99)
  quando GET /api/v1/appointments/99
  então status 404 e detail = "Consulta 99 não encontrada."
```

```
# componente (frontend): API simulada
teste mostra_erro_quando_a_api_falha_CA05
  dado a API simulada responde 500 para GET /api/v1/appointments/1
  quando a página de detalhe é aberta
  então aparece "não foi possível carregar" e o botão "tentar novamente"
```

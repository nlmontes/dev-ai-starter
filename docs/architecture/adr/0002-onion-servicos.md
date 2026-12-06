# ADR-0002: Serviços independentes em onion architecture + módulo de build platform

- **Status**: Proposta *(o starter traz este estilo como padrão; revise e mude para Aceita na Etapa 2)*
- **Data**: [AAAA-MM-DD]

## Contexto
Queremos isolar as regras de negócio de frameworks e infraestrutura, testar o domínio sem framework nem banco, e separar o sistema em serviços com fronteiras claras, que possam evoluir e ser implantados de forma independente.

## Decisão
1. **Backend organizado em módulos de build:**
   - `backend/platform/`: módulo de build técnico compartilhado (erros-base, paginação, segurança, auditoria de persistência, logs e, se houver, contexto de tenant). **Nunca contém código de domínio.**
   - `backend/services/<servico>/`: um módulo de build por serviço, cada um uma aplicação implantável própria.
2. **Onion architecture em cada serviço:** o primeiro nível de pacote é a camada (`domain`, `application`, `infrastructure`, `presentation`); dentro dela, um subpacote por agregado.
3. **Regra de dependência:** presentation → application → domain ← infrastructure. O `domain` não depende de framework (web, injeção, persistência, serialização, validação) e só usa as partes sem framework da platform.
4. **Portas e adapters:** repositórios e clientes de outros serviços ou sistemas são interfaces no domain/application, implementadas em infrastructure. Modelo de persistência ≠ agregado; o adapter converte entre eles.
5. **Verificação automática:** um teste de arquitetura em cada serviço, rodando junto dos testes rápidos (portanto também no hook de Stop). Ferramenta definida no ADR-0001.
6. **Dados:** um esquema de dados por serviço, migrations versionadas dentro de cada serviço. Um serviço não acessa o esquema de outro; referências entre serviços são só por identificador.
7. **Multi-tenant (opcional):** se o projeto atender vários tenants, todo agregado de negócio tem o identificador do tenant e os adapters sempre filtram por ele. Se não atender, remova esta decisão e as partes correspondentes da FND-001.

## Implantação
Cada serviço é implantado separadamente (porta e processo próprios). A independência vem das regras de código e de dados acima; por isso, agrupar serviços num mesmo implantável no futuro não exige reescrever código. Se o projeto preferir um único implantável desde o início (monólito modular), a estrutura e a regra de dependência continuam iguais; mudam o módulo de build que agrega os serviços, a porta única e um único contrato de API. Registrar essa escolha num ADR próprio.

## Alternativas consideradas
- **Pacote por feature (monólito):** mais simples, mas mistura regra de negócio com persistência e HTTP, e dificulta testar e separar depois.
- **Um módulo de build por camada:** isolamento garantido pelo compilador, mas muito mais configuração de build. Optamos por pacotes + teste de arquitetura.
- **Mapeamento automático entre modelos:** menos código, mais uma dependência. Começamos com mapeamento explícito; reavaliar se o volume crescer.

## Consequências
- Mais arquivos por funcionalidade (agregado, porta, adapter, modelo de persistência, DTOs, command).
- O domínio é testado com testes unitários puros, rápidos.
- As violações de camada são barradas pelo teste de arquitetura antes do review.
- O frontend precisa de um client e de tipos por serviço, e de encaminhamento por prefixo (servidor de desenvolvimento em dev; gateway em produção, ADR pendente).

# Convenções de frontend

Resumo das regras em `frontend/CLAUDE.md`. Aqui ficam os padrões de referência, independentes de framework. Na Etapa 11, acrescente trechos reais do código para cada item.

## Client por serviço
Cada serviço do backend publica o próprio contrato, então o frontend tem **um client e um conjunto de tipos gerados por serviço**, mais um núcleo compartilhado.

| Peça | Onde | Responsabilidade |
|---|---|---|
| Núcleo da API | `shared/api/core` | desembrulhar respostas; transformar erros no tipo único de erro da aplicação (com `status`, `detail` e `errors` por campo, conforme o formato padrão de erro); cabeçalhos comuns |
| Client do serviço | `shared/api/<servico>/` | **gerado** do contrato do serviço; nunca editado à mão |
| Script de geração | [caminho do script] | lista os serviços e onde está o contrato de cada um; regenera todos de uma vez |
| Encaminhamento em dev | [arquivo de configuração do servidor de desenvolvimento] | cada prefixo `/api/v1/...` vai para a porta do serviço responsável |

## Acesso a dados do servidor (`features/<feature>/api`)
- Uma **chave de cache** por recurso, organizada por hierarquia: `[recurso]`, `[recurso, 'detalhe', id]`, `[recurso, 'lista', filtros]`.
- **Leitura:** uma consulta por necessidade da tela, usando o client do serviço responsável.
- **Escrita:** uma mutação que, ao terminar, invalida as chaves afetadas (ex.: a lista do recurso).
- Erros sempre no tipo único de erro do núcleo.

## Página
Toda página de dados trata **quatro estados**:
1. **carregando:** indicador acessível;
2. **erro:** mensagem útil e botão "tentar novamente";
3. **vazio:** explicação e, se fizer sentido, a ação para criar o primeiro item;
4. **sucesso:** os dados.

## Formulários
- Validação no cliente espelhando a do backend (o backend continua sendo a fonte da verdade).
- Erros de validação da API (400) aparecem **ao lado do campo** correspondente; os demais, como mensagem geral.
- Uma biblioteca de formulários e de esquemas de validação só se for decidida em ADR.

## Estilo
- Definido em ADR (biblioteca de componentes, abordagem de CSS, tema). Depois de escolhido, não misturar abordagens.

## Nomes
- Componentes, hooks/funções de dados e utilitários seguem a convenção da linguagem escolhida, consistentes em todo o projeto.
- Testes ao lado do código, com o mesmo nome do arquivo testado.

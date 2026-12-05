# Documento de Visão — Set Point Arena

> **Sistema Web para Agendamento de Quadras de Tênis**

> **Versão do resumo:** 1.0  
> **Última atualização:** 05/12/2026  
> **Versão do documento original:** 1.0  
> **Data do documento original:** 19/10/2026  
> **Projeto:** Sistema Web para Agendamento de Quadras de Tênis (GPS)

## Visão geral do sistema

O sistema tem como propósito digitalizar e facilitar o gerenciamento de espaços destinados ao aluguel de quadras de tênis.

A aplicação permitirá que os clientes consultem as quadras disponíveis, realizem agendamentos, efetuem pagamentos e cancelem reservas. Para os proprietários, oferecerá um painel administrativo para cadastrar quadras, acompanhar os agendamentos e gerenciar o funcionamento do estabelecimento.

A solução será disponibilizada por meio de uma aplicação web desenvolvida em Flutter, com backend responsável pelo processamento das operações e gerenciamento dos dados.

## Problema identificado

O gerenciamento manual de quadras, horários, reservas, pagamentos e cancelamentos pode gerar dificuldades na organização do estabelecimento.

Entre os principais problemas identificados estão:

- Dificuldade para controlar a disponibilidade das quadras.
- Possibilidade de conflitos ou perda de horários.
- Falta de clareza para os clientes sobre as opções disponíveis.
- Dificuldade para acompanhar e organizar os agendamentos realizados.

O sistema busca solucionar esses problemas por meio de uma plataforma centralizada, intuitiva e segura.

## Principais usuários

O sistema contempla dois perfis principais:

| Usuário | Necessidades |
|---|---|
| Proprietário | Cadastrar quadras, consultar agendamentos, gerenciar reservas e recuperar a senha de acesso. |
| Cliente | Consultar quadras disponíveis, realizar agendamentos, efetuar pagamentos e cancelar reservas. |

## Principais funcionalidades

As funcionalidades foram definidas por meio de seis histórias de usuário:

| ID | Funcionalidade | Perfil |
|---|---|---|
| HU1 | Recuperação de senha | Proprietário |
| HU2 | Consulta de quadras disponíveis | Cliente |
| HU3 | Consulta dos agendamentos realizados | Proprietário |
| HU4 | Cancelamento de agendamentos | Cliente |
| HU5 | Cadastro de novas quadras | Proprietário |
| HU6 | Pagamento dos agendamentos | Cliente |

Cada história de usuário possui cenários de teste principais e alternativos, especificando o comportamento esperado do sistema em diferentes situações.

## Requisitos não funcionais

O documento estabelece requisitos relacionados à qualidade e ao funcionamento da aplicação:

| ID | Categoria | Requisito |
|---|---|---|
| RNF1 | Usabilidade | Interface intuitiva, sem necessidade de treinamento prévio. |
| RNF2 | Desempenho | Tempo de resposta de até 2 segundos para carregamento das telas e processamento dos agendamentos. |
| RNF3 | Segurança | Armazenamento seguro das senhas. |
| RNF4 | Disponibilidade | Disponibilidade mínima de 99% durante o horário comercial e os períodos de pico. |
| RNF5 | Desempenho e carga | Suporte a pelo menos 80 usuários simultâneos sem comprometer o tempo de resposta estabelecido. |
| RNF6 | Regras de negócio | Registro do horário exato dos cancelamentos para aplicação das regras de estorno. |
| RNF7 | Confiabilidade | Backups diários automáticos do banco de dados, com logs. |
| RNF8 | Manutenção | Atualizações e manutenções preferencialmente durante a madrugada. |
| RNF9 | Plataforma | Funcionamento em navegadores modernos e desenvolvimento em Flutter. |

## Premissas e restrições

### Premissas

- Utilização de planos gratuitos para banco de dados e hospedagem do backend, evitando custos financeiros reais de infraestrutura.
- Os clientes possuem acesso à internet e utilizam navegadores web modernos e atualizados.

### Restrições

- O sistema deverá ser desenvolvido em Flutter.
- O prazo de entrega estabelecido é 06/12/2026.
- O desenvolvimento será realizado por uma equipe com número limitado de integrantes.
- O acesso será realizado pelo navegador, sem necessidade de instalação de um software separado.

## 8. Gerenciamento e organização do projeto

O projeto adota uma metodologia ágil, com atividades organizadas em sprints, tarefas e metas.

O acompanhamento do desenvolvimento considera tarefas concluídas e commits realizados semanalmente.

O planejamento contempla uma Estrutura Analítica do Projeto (EAP), abrangendo documentação, desenvolvimento, testes e entrega final. O cronograma será acompanhado por meio de um gráfico de Gantt.

O documento também prevê o levantamento e a classificação dos riscos do projeto, considerando probabilidade, impacto e estratégias de mitigação.

## 9. Considerações finais

O Set Point Arena busca oferecer uma solução digital para facilitar tanto a experiência dos clientes quanto o gerenciamento do estabelecimento.

A centralização das informações e a automatização dos processos de consulta, agendamento, pagamento e cancelamento contribuem para uma administração mais organizada, reduzindo conflitos de horários e facilitando o acesso dos clientes aos serviços oferecidos.

O Documento de Visão estabelece a base para os demais documentos de planejamento e para as etapas de desenvolvimento do sistema.

---

## Documento completo

A versão completa do Documento de Visão, incluindo as histórias de usuário, cenários de teste e especificações detalhadas dos requisitos, pode ser encontrada em:

**Localização:** `docs/documentos-completos/Documento de Visão.pdf`

---

## Histórico de revisões

| Data | Versão | Descrição |
|---|---|---|
| 19/10/2026 | 1.0 | Criação do Documento de Visão original. |
| 05/12/2026 | 1.0 | Elaboração do resumo para documentação do repositório. |

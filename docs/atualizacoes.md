# Set Point Arena — Documentação do Projeto

Sistema Web para Agendamento de Quadras de Tênis

**Equipe:** Christiane Barros Giestas Soares · Ivyna Alves Santos Magalhães · Milton Paulo de Magalhães Júnior · Nicholas Arthur Guimarães Andrade · Vívian Evelyn Duarte
**Prazo final da disciplina:** 06/12/2026 · **Entrega interna planejada:** 03/12/2026
**Base:** Guia PMBOK (planejamento, execução e controle) · **Ciclo de vida:** ágil, em 4 Sprints

> Legenda: ✅ confirmado nos documentos/relatório · ⚠️ **CONFIRMAR** (divergência entre documentos e implementação) · 📝 a preencher.

---

## 1. Mapa dos artefatos

| Artefato | Versão atual | Situação após a revisão final |
| :-- | :-- | :-- |
| Documento de Visão | 1.1 (29/10/2026) | Atualizar para 1.2 (seção 2 abaixo) |
| Documento de Requisitos | — | Consolidado na seção 3 (IDs padronizados entre Visão, Qualidade e testes) |
| EAP | — | Proposta derivada do cronograma na seção 4 (conferir com a EAP original) |
| Cronograma / Gerenciamento do Tempo | 1.1 | Atualizar datas, sprints e figura do Gantt (seção 5) |
| Plano de Gerenciamento de Riscos | 1.0 | Trocar Firebase por Django/DRF e registrar status dos riscos (seção 6) |
| Plano de Gerenciamento da Qualidade | 1.0 | Preencher placeholder, atualizar CI e resultados dos testes (seção 7) |
| Planilha de Custos | — | Atualizar tecnologias e incluir valores realizados (seção 8) |
| Relatório Set Point Arena (implementação) | — | Adicionar introdução, conclusão e link do GitHub |

---

## 2. Visão (Correção em andamento)

**Propósito.** Permitir que espaços que alugam quadras de tênis organizem seus horários de forma digital: o cliente consulta quadras e horários e agenda e cancela pela web; o proprietário cadastra e gerencia quadras e acompanha as reservas.

**Problema.** Dificuldade em organizar cadastro de quadras, disponibilidade, agendamento e cancelamento sem conflitos, com risco de perda de horários e falta de clareza para o cliente.

**Usuários.**
- **Proprietário:** acessa painel autenticado (token), cadastra e gerencia quadras, consulta agendamentos por data e período.
- **Cliente (usuário comum):** não possui conta; informa apenas nome completo e telefone. Consulta quadras e horários ocupados, agenda e cancela. O telefone identifica o cliente para o limite diário.

**Funcionalidades de alto nível.** Cadastro/gestão/ativação de quadras · consulta de quadras e horários · agendamento de 1 hora, máximo de 2 por dia por cliente, sem conflito na mesma quadra/horário · cancelamento com liberação do horário · consulta de agendamentos com filtros · previsão do tempo (API Open-Meteo) · ⚠️ recuperação de senha do proprietário · ⚠️ pagamento com cronômetro de 10 min e comprovante.

**Tecnologias (final).** Frontend: Flutter/Dart (Web). Backend: Python, Django e Django REST Framework. Banco: SQLite (desenvolvimento) com suporte a PostgreSQL. Integração: HTTP/JSON. CI: GitHub Actions.

**Premissas.** Infraestrutura em planos gratuitos; clientes com internet banda larga e navegador moderno.
**Restrições.** Flutter obrigatório; entrega até 06/12/2026; equipe de 5 integrantes (4 h/dia cada).

---

## 3. Requisitos

### 3.1 Funcionais

| ID | Requisito (origem) | Situação |
| :-- | :-- | :-- |
| RF01 | Proprietário recupera a senha (HU1) | ⚠️ não citado no relatório de implementação |
| RF02 | Cliente consulta quadras disponíveis (HU2) | ✅ |
| RF03 | Proprietário consulta agendamentos já realizados, com filtro por data e período (HU3 + relatório por período) | ✅ |
| RF04 | Cliente cancela agendamento; horário é liberado (HU4) | ✅ |
| RF05 | Proprietário cadastra novas quadras (HU5) | ✅ |
| RF06 | Pagamento do agendamento, comprovante e expiração em 10 min (HU6) | ⚠️ relatório cita "confirmação automática", sem pagamento |
| RF07 | Login e controle de acesso do proprietário | ✅ autenticação por token |
| RF08 | Reservar horário: 1 h, máx. 2 por dia por cliente (telefone), nome e telefone obrigatórios, sem conflito | ✅ |
| RF09 | Consultar horários disponíveis/ocupados | ✅ |
| RF10 | Gerenciar, ativar e inativar quadras (quadra inativa não aceita reserva) | ✅ |
| RF11 | Exibir previsão do tempo (Open-Meteo) — funcionalidade adicional | ✅ |

### 3.2 Não funcionais

| ID | Categoria | Requisito |
| :-- | :-- | :-- |
| RNF1 | Usabilidade | Intuitivo para novos usuários, sem treinamento |
| RNF2 | Desempenho | Resposta ≤ 2 s nas telas e agendamentos |
| RNF3 | Segurança | Senhas armazenadas com criptografia |
| RNF4 | Disponibilidade | ≥ 99% no horário comercial e picos |
| RNF5 | Carga | 80 usuários simultâneos sem passar de 2 s |
| RNF6 | Regras de negócio | Timestamp exato dos cancelamentos |
| RNF7 | Confiabilidade | Backups diários automáticos com logs |
| RNF8 | Manutenção | Manutenções preferencialmente de madrugada |
| RNF9 | Plataforma | Navegadores web modernos; Flutter |

---

## 4. EAP (proposta derivada do cronograma — conferir com a EAP original)

```
Set Point Arena
├── 1. Gerenciamento do projeto
│   ├── 1.1 Documento de Visão
│   ├── 1.2 Documento de Requisitos
│   ├── 1.3 EAP e Cronograma (GanttProject)
│   ├── 1.4 Plano de Riscos
│   ├── 1.5 Plano de Qualidade
│   ├── 1.6 Planilha de Custos
│   └── 1.7 Monitoramento e relatório final
├── 2. Backend (Django + DRF)
│   ├── 2.1 Infraestrutura: banco de dados e API
│   ├── 2.2 Quadras: cadastro, gestão e disponibilidade
│   ├── 2.3 Agendamento e regras (conflito, limite diário, 1 h)
│   ├── 2.4 Cancelamento e liberação de horário
│   ├── 2.5 Autenticação por token e área do proprietário
│   ├── 2.6 Consulta de agendamentos (filtros data/período)
│   ├── 2.7 Integração Open-Meteo
│   └── 2.8 Pagamento, cronômetro de 10 min e comprovante  ⚠️
├── 3. Frontend (Flutter Web)
│   ├── 3.1 Prototipação UI/UX
│   ├── 3.2 Telas do cliente (quadras, horários, agendamento, cancelamento)
│   ├── 3.3 Painel do proprietário
│   └── 3.4 Serviços de comunicação com a API
├── 4. Qualidade e testes
│   ├── 4.1 CI (backend-ci.yml e flutter-ci.yml)
│   ├── 4.2 Testes unitários, de widget, integração e aceitação
│   └── 4.3 Teste de carga (80 usuários / 2 s)
└── 5. Implantação e entrega
    ├── 5.1 Repositório, branches e Pull Requests
    ├── 5.2 Publicação web e backup
    └── 5.3 Apresentação funcional
```

---

## 5. Cronograma

**Base:** planilha de custos (versão alinhada ao arquivo `.gan`). Início 12/10/2026 · entrega interna 03/12/2026 · prazo 06/12/2026. Capacidade: 5 pessoas × 4 h = 20 h-pessoa/dia. Dependências do tipo Término-Início, com antecipação (Lead) do frontend com dados mockados e espera (Lag) antes do teste de carga.

| Sprint | Atividade | Início | Duração (dias) | Horas | Responsável |
| :-- | :-- | :-- | :--: | :--: | :-- |
| 1 | Infra: banco de dados e API | 12/10 | 4 | 16 | 📝 |
| 1 | HU5: Cadastro de quadras | 16/10 | 6 | 36 | 📝 |
| 2 | HU2: Consulta de quadras | 22/10 | 5 | 40 | 📝 |
| 2 | HU1: Recuperação de senha ⚠️ | 02/11 | 5 | 30 | 📝 |
| 3 | HU6: Integração de pagamento ⚠️ | 09/11 | 5 | 40 | 📝 |
| 3 | HU6: Cronômetro de 10 min e comprovante ⚠️ | 14/11 | 5 | 40 | 📝 |
| 4 | HU4: Cancelamento de agendamento | 19/11 | 4 | 32 | 📝 |
| 4 | HU3: Histórico de agendamentos | 27/11 | 3 | 24 | 📝 |
| 4 | Testes de carga (80 usuários / 2 s) | 30/11 | 3 | 12 | 📝 |
| — | Complementos X01–X11 (login, reserva, horários, gestão de quadras, relatórios, artefatos, UI/UX, testes, implantação, apresentação) | — | — | 174 | 📝 |

**Total:** 270 h (atividades) + 174 h (complementos) = **444 h-pessoa**.

**Marcos:** M1 Visão e requisitos · M2 Planos alinhados · M3 Primeiro incremento · M4 Protótipo completo · M5 Pré-entrega (até 06/12/2026).

**Controle de mudanças:** prazo fixo; mudanças não estendem o prazo e são tratadas por *fast-tracking* e redistribuição de esforço.

---

## 6. Riscos (atualizado para a stack final)

| ID | Área | Risco | Prob. | Impacto | Grau | Mitigação | Contingência | Status |
| :-- | :-- | :-- | :-: | :-: | :-: | :-- | :-- | :-- |
| R01 | Funcionalidades | Regras de agendamento falhas (reserva duplicada, >2 por dia) | Alta | Alto | Alto | Validações no backend, restrições de integridade e transações, testes | Corrigir validações e ajustar registros | 📝 |
| R02 | Funcionalidades | Dificuldade em funcionalidades obrigatórias (autenticação, relatórios) | Média | Alto | Alto | Requisitos detalhados e essenciais primeiro | Reorganizar tarefas | 📝 |
| R03 | Backend | Falha de integração Flutter ↔ API Django REST | Média | Alto | Alto | Testes de integração desde o início, serviços centralizados no frontend | Revisar integração e restaurar última versão funcional | 📝 |
| R04 | Backend | Permissões/autenticação mal configuradas na API (acesso indevido) | Média | Alto | Alto | Autenticação por token nas rotas administrativas, `.env` fora do repositório | Restringir acessos, corrigir e auditar alterações | 📝 |
| R05 | Prazo | Atraso por estimativa incorreta | Alta | Alto | Alto | Sprints e acompanhamento semanal | Repriorizar obrigatórias | 📝 |
| R06 | Prazo | Atraso em testes e correções | Média | Alto | Alto | Tempo reservado no cronograma e CI | Corrigir críticos primeiro | 📝 |
| R07 | Coordenação | Requisitos mal interpretados | Média | Médio | Médio | Registrar dúvidas e decisões | Revisar artefatos afetados | 📝 |
| R08 | Coordenação | Mudança de escopo/critérios sem alinhamento | Média | Médio | Médio | Registrar premissas | Atualizar requisitos, EAP e cronograma | 📝 |
| R09 | Equipe | Indisponibilidade por provas/estágios | Alta | Alto | Alto | Tarefas conforme disponibilidade | Redistribuir atividades | 📝 |
| R10 | Equipe | Dificuldade técnica com Flutter, Dart ou Django/DRF | Média | Médio | Médio | Estudos iniciais, funcionalidades simples primeiro | Transferir tarefas críticas | 📝 |
| R11 | Infraestrutura | Indisponibilidade do banco ou da hospedagem | Baixa | Alto | Médio | Monitoramento, backups | Ambiente local de demonstração (SQLite) | 📝 |
| R12 | Infraestrutura | Incompatibilidade de versões (Flutter, Python, Django, bibliotecas) | Média | Médio | Médio | Padronizar versões; CI valida | Reverter para versões estáveis | 📝 |
| R13 *(novo)* | Integração externa | Falha ou indisponibilidade da API Open-Meteo | Média | Baixo | Baixo | Tratamento de falhas de serviço externo | Exibir tela sem previsão | 📝 |
| R14 *(novo)* | Configuração | Vazamento de credenciais/arquivos `.env` | Baixa | Alto | Médio | `.gitignore` e `.env.example` | Rotacionar credenciais | 📝 |
| R15 *(novo)* | Dados | Inconsistência de migrações do banco entre integrantes | Média | Médio | Médio | CI verifica migrações | Reaplicar migrações a partir da `develop` | 📝 |

---

## 7. Qualidade

**Prioridades:** Confiabilidade, Usabilidade e Segurança (altas); Desempenho, Manutenibilidade e Portabilidade (médias).

**Stack de qualidade na prática**
- **CI (GitHub Actions):** `backend-ci.yml` (Pull Request para `develop`/`main` ou manual: dependências, `check` do Django, migrações, testes) e `flutter-ci.yml` (qualquer Pull Request, push em `develop`/`main` ou manual: dependências, formatação Dart, `flutter analyze`, `flutter test`, build Web release). Concorrência controlada: execuções antigas do mesmo grupo são canceladas.
- **Gerenciamento da configuração:** branches `main` (versão consolidada), `develop` (integração) e branches por funcionalidade; integração por Pull Request. `.gitignore` cobre temporários, dependências, ambientes virtuais e `.env` (exceto `.env.example`).
- **Organização:** backend em models, serializers, views, rotas e serviços; frontend em modelos, serviços de API e configuração de conexão.

**Definição de pronto:** implementado conforme o requisito · código revisado por outro integrante · testes passando com CI verde · `flutter analyze` sem avisos · sem defeitos críticos ou altos · documentação atualizada.

**Métricas e metas**

| Métrica | Meta | Resultado |
| :-- | :-- | :-- |
| Tempo de resposta na consulta de horários | ≤ 2 s (80 usuários simultâneos) | 📝 |
| Defeitos críticos abertos | 0 na entrega | 📝 |
| Cobertura de testes | ≥ 70% geral; ≥ 90% nas regras de agendamento | 📝 |
| Avisos do analisador | 0 | 📝 |
| PRs revisados antes do merge | 100% | 📝 |
| Requisitos com caso de teste | 100% | 📝 |
| IDP / IDC (prazo e custo) | ≥ 0,9 | 📝 |
| Disponibilidade | ≥ 99% em horário comercial | 📝 |

**Validações de regra de negócio implementadas (backend):** campos obrigatórios; validação e padronização de telefone; bloqueio de datas passadas; bloqueio de quadras inativas; limite diário por cliente; prevenção de conflito de horário; autenticação nas operações administrativas; tratamento de requisições inválidas e de falhas em serviços externos; restrições de integridade e transações no banco.

**Defeitos:** registro em GitHub Issues → classificar (Crítica/Alta/Média/Baixa) → atribuir → corrigir → retestar → fechar.

**Matriz requisito × caso de teste**

| Requisito | Casos | Status |
| :-- | :-- | :-- |
| RF01 | TC-01 a TC-03 | 📝 |
| RF02 | TC-04, TC-05 | 📝 |
| RF03 | TC-06, TC-07 | 📝 |
| RF04 | TC-08 a TC-10 | 📝 |
| RF05 | TC-11 a TC-13 | 📝 |
| RF06 | TC-14 a TC-16 | 📝 |
| RNF1 a RNF8 | TC-17 a TC-24 | 📝 |
| RNF9 | *(sem caso — criar TC-25: navegadores)* | 📝 |
| Concorrência (mesmo horário e quadra) | TC extra | 📝 |

---

## 8. Custos

**Premissas:** 5 desenvolvedores · 4 h/dia · R$ 15,00/h (frontend, backend e testes) · contingência 10% · infraestrutura em planos gratuitos por 2 meses (12/10 a 03/12/2026).

| Categoria | Valor |
| :-- | :-- |
| Mão de obra: atividades do cronograma (270 h) | R$ 4.050,00 |
| Mão de obra: complementos de escopo (174 h) | R$ 2.610,00 |
| Ferramentas, infraestrutura e outros | R$ 0,00 |
| **Subtotal** | **R$ 6.660,00** |
| Reserva de contingência (10%) | R$ 666,00 |
| **Orçamento estimado** | **R$ 7.326,00** |

**Demais custos (todos R$ 0,00):** Flutter/Dart SDK, Python/Django/DRF, IDE, GitHub e GitHub Actions, ferramenta de prototipação, banco de dados e backend, hospedagem web, API Open-Meteo, gateway de pagamento em ambiente de teste ⚠️ (manter apenas se o pagamento foi implementado).

**Linha de base × realizado**

| Item | Planejado | Realizado |
| :-- | :-: | :-: |
| Horas totais | 444 h | 📝 |
| Custo de mão de obra (sem contingência) | R$ 6.660,00 | 📝 |
| Contingência utilizada | R$ 666,00 disponível | 📝 |
| IDC / IDP | — | 📝 |

---

## 9. Pendências antes do fechamento

1. Confirmar o escopo final: recuperação de senha, pagamento, cronômetro de 10 min e comprovante.
2. Re-exportar a Figura 1 do GanttProject com as datas finais (a versão atual mostra entrega em 18/12/2026).
3. Preencher responsáveis por atividade, status dos riscos, resultados dos testes e horas realizadas.
4. Acrescentar introdução, conclusão e link do GitHub ao relatório final.

# Equipe Fred CRM — Gestão de Leads Imobiliários

O **Equipe Fred CRM** é um sistema proprietário de gestão de relacionamento com clientes (CRM) desenvolvido sob medida para a **Equipe Fred**, liderada por Matheus Almeida (@diretorfred). Este sistema tem como objetivo principal otimizar a captação, o atendimento e o fechamento de negócios no mercado imobiliário, se caracterizando por um fluxo dinâmico em tempo real e apresentando uma identidade visual de estilo "Premium" monocromática (Vinho/Bordeaux), se desvencilhando de soluções genéricas do mercado.

---

## 🚀 Tecnologias e Stack

- **Linguagem / Framework:** Ruby 3.3.1 e Ruby on Rails 8.1
- **Banco de Dados:** PostgreSQL (hospedado via Supabase ou baremetal)
- **Frontend / UI:** 
  - Hotwire (Turbo + Stimulus) para reatividade sem arquiteturas SPAs complexas.
  - O design utiliza componentes e lógicas construídas com Bootstrap 5 e jQuery, além de Font Awesome 6.
  - Chart.js (com a biblioteca Chartkick) para a montagem dos Dashboards.
  - Sortable.js (via Stimulus) configurado para arrastar itens no Kanban e ordenar o motor de filas.
- **Processamento Assíncrono:** Redis acoplado com Sidekiq.
- **Tempo Real:** ActionCable (WebSockets) responsável pelo chat omnichannel instantâneo e badges do menu.
- **Testes:** RSpec para o escopo de testes unificados, FactoryBot e Faker.

---

## 🎨 Identidade Visual (Design Premium e Sofisticado)

Todo o ecossistema visual adere a orientações estritas documentadas para proporcionar uma percepção elegante:
- **Cores Primárias:** Um set monocromático variando entre o _Vinho Principal_ (`#8B1A2F`) até fundos quase pretos (ex: _Vinho Profundo_ `#2D0A14`). 
- **Feedback Visual:** Verde escuro sólido (`#2E7D4F`) pontua fechamentos de Sucesso e negócios concretizados, cor Âmbar (`#B8860B`) para agendamento de visitas ou atenção e Vermelho clássico e claro (`#C0392B`) alertando atividades em atraso e emergências.
- **Modo Dark Nativo e Iluminação Subjetiva:** A experiência baseia-se numa modelagem "Surface e Elevated", ou seja, cards (`#3D1020`) são elevados diante do `body` muito escuro. Não existe variação *Light Mode*. A tipografia usada é a font *Inter*.

---

## 🏗 Arquitetura do Sistema e Domínio

A premissa da arquitetura orbita em torno de corretores (`Sellers`) lidando com carteiras contendo potenciais clientes (`Leads`) engajados sobre certos imóveis (`Properties`), que se agrupam dentro da corporação macro (`Company`). Todo o sistema se agrupa em isolamento Tenant-like (cada request atende a company referida).

### Principais Entidades e Tabelas de Banco

*   **Company:** Organização ou agência imobiliária com configurações e janelas de funcionamento (`business_hours`).
*   **Seller:** Os usuários que perfazem logins no sistema (Perfis: Administrador, Gerente ou Corretor). Funcionalidade de conta de multi-login implementada.
*   **Lead:** Um negócio potencial. Sofre fluxo contínuo ao longo de suas _Stages_: `novo`, `em_atendimento`, `visita_agendada`, `proposta`, `fechado`, `arquivado` e o `bolsao`. Recebe marcações (`Tags`), `Proposals` (Propostas com valor em Reais) e auditações extensas.
*   **Activity:** O calendário interno do vendedor (Visitas, ligações, retornos). Podem possuir o estado de Atrasadas ou Pendentes.
*   **Message:** Histórico híbrido no chat (Inbounds pelo WhatsApp, e-mails, notas digitadas ou balões do sistema avisando distribuições).
*   **Distribution Queues e Check-ins:** Entidades para modelagem do Robô de Distribuição. Estabelecem as regras de direcionamento e prioridade.

### Estrutura de Rotas Base

Como o projeto servirá módulos webhook abertos, os painéis são delimitados sob o namespace `/webapp/`:
*   **`/webapp/leads`**: Relacionamento massivo, exibição listada ou leitura profunda de perfil (painel subdividido em 2 colunas com o histórico de chat integrado a formulários dinâmicos de dados).
*   **`/webapp/leads_funnel`**: Renderização Kanban tradicional com persistência via _Drag-and-Drop_.
*   **`/webapp/distribution_lines`**: Editor das linhas logísticas que dividem ou retêm contatos novos e Bolsão de Leads.
*   **`/webapp/dashboard` & `/webapp/company_overviews`**: Os visões macro com _Medalhas de Performance_ para usuários e Gráficos gerenciais filtráveis pelo período.

---

## ⚙️ Regras de Negócio Importantes e Serviços Base (Services)

O CRM prefere manter controladores simples (magros), e delega processamento para Objetos de Serviço (Services) no diretório `app/services`:

*   **Processamento e Envio Automático (`DistributeLead`):** Realiza uma varredura sobre as `DistributionQueue` ativas (da Maior à Menor prioridade). Ao combinar um match de regra com o contato entrante, verifica qual o próximo usuário de check-in rodando a máquina de estado por **Round-Robin**; enviando ao corretor via ActionCable, disparando Web Push.
*   **Controle de Entrada Ominichannel (`CreateLead`):** Impede enxurrada orgânica ou duplicada consolidando número de fones telefônicos únicos, associando-os à equipe correta e acionando o robo distribuidor.
*   **Fechamento e Arquivo (`ArchiveLead`, `CloseLeadDeal`):** Interrompe contadores de abandono temporal, descarta o motor de atraso Sidekiq associado e estipula os valores declarados financeiramente para alimentar KPIs.
*   **Push App System (`SendPushNotification`):** Utiliza conexões PWA / Web Push ou FCM para instigar em tela uma distribuição, forçando retenção ágil do analista comercial (o corretor é avisado inclusive com abas inativas do Chrome).

---

## 🧩 Filas de Background (Jobs Sidekiq)

Atuando sempre por trás das cortinas via Redis + Sidekiq:

*   **`DistributeLeadJob`:** Efetua o processo de alocação Round-Robin liberando os webhooks externos mais rápido sem timeout de tempo de requisição.
*   **`BucketLeadCheckJob` (Horário Cron-Like):** A cada hora varre o banco detectando corretores com leads classificados como _Em Atendimento_ que não responderam as interações ou deram abandono temporal de X horas: o software reverte a posse transformando-o num lead de `Bolsão` para outro vendedor capturá-lo, protegendo a conversão do imóvel.
*   **`OverdueActivityJob`:** Motor automático a cada meia hora que rebaixa uma tarefa futura do corretor ao status imperativo *Atrasada*.

---

## 📡 Webhooks Externos Associados

*   **Meta Graph API (Facebook Leads):** A rota em `POST /webhooks/facebook` converte pacotes contendo nomes de forms em Lead puro do CRM.
*   **WhatsApp Webhook:** A rota `POST /webhooks/whatsapp` providencia conexão em tempo útil extraindo textos em `messages` reais gerando alertas diretos via `LeadChannel` ao view aberto no monitor do atendente.

---

## 💻 Procedimentos de Setup (Como Desenvolver)

Procedimento direto e básico adotado num ambiente Rails limpo e moderno.

1.  **Clone e Dependências Iniciais:** 
    Respeite as dependências de Ruby na versão (`3.3.1`). Deve haver PostgreSQL ativo e um processo em background do Redis local instalado em sua máquina.

2.  **Configurações de Ambiente (.env):**
    Preencha adequadamente os mapeamentos de DB usando o exemplo pré-existente.
    ```bash
    cp .env.example .env
    ```

3.  **Bootstrapping Inicial Mágico:**
    O projeto é dependente altamente das sementes falsas iniciais criadas pelo Faker para operar sua tela de demonstração inicial. Execute:
    ```bash
    bundle install
    rails db:create db:migrate
    rails db:seed
    ```

4.  **Iniciar o Servidor em Ambiente de Homologação Local:**
    Recomenda-se abrir janelas de terminal ou usar soluções Procfile para agrupar as três interfaces do engine simultaneamente:
    ```bash
    redis-server
    bundle exec sidekiq
    rails server
    ```
    (Acesse tipicamente via `localhost:3000`)

---

## 📌 Progresso de Validação

O software roda a partir de Módulos divididos em 7 Fases cruciais de concepção estrutural.

*   ✅ Fases Completas (1 a 4): Abrangem Fundações, Módulo pesado de Leads, Todo o Pipeline Algorítmico do Robô de Distribuição em Round-Robin (e Bolsão) e Telas Macro incluindo Dashboards Chart.js e ranking.
*   🟡 Fases em Execução (5 e 6): Englobamento da máquina de canais do WhatsApp e API Facebook Leads e arquitetura final dos Web Push + Módulos Administrativos de Cadastros básicos (`Companies`, `Configs`).
*   🔜 Fase Projetada Final (7): Monitoramento de Queries lentas com Bullet, estabilização dos testes RSpec a 80%, dockerização do Stack de Produção e CI/CD.

_(Consulte `TODO.md` e `ARCHITECTURE.md` para visualizar as rotas pontuais detalhadas)._

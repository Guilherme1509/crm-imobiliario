# Progresso do Desenvolvimento — CRM Imobiliário

## FASE 1: Fundação
- [x] Gemfile com todas as gems necessárias + bundle install
- [x] database.yml configurado para Supabase via DATABASE_URL
- [x] Migrations de todos os models
- [x] Models com validações, associations, scopes e callbacks
- [x] Seeds realistas (2 companies, sellers, leads, filas, imóveis, tags)
- [x] Devise configurado para Seller com login por username
- [x] Multi-login: endpoint set_multi_user, sessão com array de IDs
- [x] Layout base: sidebar vinho + navbar + conteúdo
- [x] before_action :authenticate_seller! em todos os controllers /webapp
- [x] before_action :set_current_company (escopo por company do seller)
- [x] Controller navigation_badge para badges do menu (JSON)
- [x] Commit: feat/fase-1-fundacao

## FASE 2: Módulo Leads
- [x] LeadsController com actions: index, show, create, update, archive, close_deal, favorite
- [x] Lista de leads: 5 abas (A Fazer, Visitas, Futuras, Favoritos, Todos) com contadores
- [x] Cards de lead na listagem: nome, imóvel, stage, fonte, data recebimento, próxima atividade
- [x] Badge "Não interagido" vermelho nos leads sem mensagem de saída
- [x] Atividade atrasada exibida em vermelho (#e74c3c)
- [x] Busca por nome/telefone (pg_search)
- [x] Filtros: fonte, stage, responsável, período, etiqueta
- [x] Seleção múltipla com checkbox + ações em lote (redistribuir, arquivar, etiquetar)
- [x] Botão flutuante "+ Criar novo lead" (position: fixed, bottom-right)
- [x] Paginação com Pagy (25 por página)
- [x] Ordenação: mais recente, mais antigo, próxima atividade
- [x] Tela de detalhe: layout 2 colunas (chat + painel)
- [x] Chat: histórico de mensagens estilo balões in/out
- [x] Chat: mensagens do sistema (lead recebido, atividade criada) em cinza centralizado
- [x] Chat: textarea envio + dropdown mensagens prontas
- [x] Chat: botão "Sugestão de imóveis" abre modal com filtros (tipo, quartos, valor, bairro)
- [x] Painel direito: dados do lead, botões de ação (proposta, arquivar, fechar)
- [x] Painel direito: atividade atual com cor de status
- [x] Painel direito: botão "Criar nova atividade" com modal
- [x] Painel direito: etiquetas (select + criar nova)
- [x] Painel direito: observações com autosave (Stimulus, 3s debounce)
- [x] Painel direito: histórico de ações (lead_audits) colapsável
- [x] Modal de arquivar: seletor de motivo + confirmar
- [x] Modal de proposta: valor, tipo negociação, notas
- [x] Modal de fechar negócio: valor final + confirmar
- [x] Serviços: CreateLead, ArchiveLead, CloseLeadDeal
- [x] Stimulus controllers: autosave, activity_form, lead_chat
- [x] Testes: spec/models/lead_spec.rb, spec/services/, spec/requests/
- [x] Commit: feat/modulo-leads

## FASE 3: Distribuição de Leads
- [x] Service DistributeLead com lógica completa de filas
- [x] Model DistributionQueue: matches?(lead) com rules jsonb
- [x] Model Company: business_open? com base em business_hours jsonb
- [x] DistributionLinesController: index, create, update, destroy, reorder, toggle
- [x] View: lista de filas ordenáveis (drag & drop com Sortable.js via Stimulus)
- [x] View: card de cada fila com nome, próximo a receber, usuários ativos, regras
- [x] View: abas Filas / Auditoria / Captações / Check-in
- [x] Toggle ativo/inativo via AJAX (Turbo Stream)
- [x] Modal criar/editar fila: nome, sellers, regras de entrada
- [x] Bolsão: lista de leads sem responsável
- [x] Bolsão: botão "Pegar para mim" em cada lead
- [x] Job: BucketLeadCheckJob (Sidekiq-Cron, 1h)
- [x] Job: DistributeLeadJob
- [ ] Badge bolsão no menu lateral (verde)
- [x] Testes: spec/services/distribute_lead_spec.rb
- [x] Commit: feat/distribuicao

## FASE 4: Visualizações
- [x] Funil Kanban: colunas por stage com scroll horizontal
- [x] Kanban: header da coluna (nome, valor total R$, contagem)
- [x] Kanban: cards arrastáveis com Sortable.js
- [x] Kanban: ao soltar em nova coluna → PATCH move_stage via fetch
- [x] Kanban: filtros (período, seller, origem)
- [x] Dashboard: grid responsivo com widgets KPI
- [x] Dashboard: 4 tipos de gráfico com Chart.js (linha, donut, barras, ranking)
- [x] Dashboard: seletor de período (hoje/semana/mês/90d)
- [x] ChartsController: endpoints JSON (leads_timeline, leads_by_stage, leads_by_origin, seller_ranking)
- [x] Dashboard: cache por 15 minutos
- [x] Gestão: ranking de corretores com medalhas e taxa de conversão
- [x] Gestão: alertas automáticos (sem contato, bolsão, atividades atrasadas)
- [x] Gestão: mapa de calor de horários de leads
- [x] Gestão: parabenizar corretor com Notification model
- [x] Model Notification com migration
- [x] Cache Redis para dados de gestão (10 min)
- [x] Commit: feat/visualizacoes

## FASE 5: Integrações
- [ ] Webhook Facebook Lead Ads (GET verify + POST receive)
- [ ] Model LeadSourceIntegration
- [ ] View integrações: cards com logo Facebook, status, botão deletar
- [ ] Email único de captação por company
- [x] Service Worker (public/service_worker.js)
- [x] PushSubscriptionsController (salvar subscription)
- [x] Service SendPushNotification
- [x] ActionCable: LeadChannel (mensagens em tempo real)
- [x] ActionCable: NotificationsChannel (badges em tempo real)
- [x] Stimulus controller: cable_controller.js (notifications_controller.js + lead_realtime_controller.js)
- [x] Job: OverdueActivityJob (Sidekiq-Cron, 30min)
- [x] WhatsApp Business API webhook (GET verify + POST receive + ProcessWhatsappWebhookJob)
- [ ] Commit: feat/integracoes

## FASE 6: Relatórios e Configurações
- [ ] Relatório Geral (chart + filtro 31 dias + exportar CSV)
- [ ] Relatório Visitas e Negócios Fechados
- [ ] Relatório Métricas de Desempenho
- [ ] Relatório Fechados por Origem
- [ ] Relatório Fechados por Tipo
- [ ] Relatório de Leads (listagem completa exportável)
- [ ] Relatório Acompanhamento de Uso
- [ ] Relatório por Imóvel
- [ ] Job ExportReportJob (gera CSV e envia por email)
- [ ] SellersController: CRUD + envio de convite por email
- [ ] SettingsController: nome empresa, toggles, horário de funcionamento
- [ ] CompaniesController: CRUD de equipes
- [ ] LeadSourceConfigsController: CRUD de portais/fontes
- [ ] LostReasonConfigsController: CRUD de motivos de arquivamento
- [ ] AlertsController: configurar tempo sem atendimento
- [ ] TagsController: CRUD com seletor de cor
- [ ] UsageControlController: log de auditoria paginado
- [ ] LeadFromSpreadsheetController: upload e importação de CSV
- [ ] Commit: feat/relatorios-config

## FASE 7: Qualidade e Deploy
- [ ] Rodar Bullet e corrigir todos os N+1 queries
- [ ] Cache Redis: navigation_badge (30s), gestão (5min), relatórios (10min)
- [ ] Cobertura de testes >= 80% (todos os models + services críticos)
- [ ] System tests: fluxo receber lead → distribuir → atender → fechar
- [ ] Dockerfile multi-stage para produção
- [ ] docker-compose.yml (app, db, redis, sidekiq, nginx)
- [ ] .env.example com todas as variáveis necessárias
- [ ] GitHub Actions: CI (RSpec) + CD (deploy automático)
- [ ] Commit: feat/qualidade-deploy

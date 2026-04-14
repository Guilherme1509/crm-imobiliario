cat > ARCHITECTURE.md << 'EOF'
# Arquitetura do CRM Imobiliário

## Mapa de módulos e rotas

| Módulo                       | Rota                                  | Status |
|------------------------------|---------------------------------------|--------|
| Leads (lista)                | GET /webapp/leads                     | [ ]    |
| Lead (detalhe)               | GET /webapp/leads/:id                 | [ ]    |
| Lead (criar)                 | POST /webapp/leads                    | [ ]    |
| Lead (arquivar)              | PATCH /webapp/leads/:id/archive       | [ ]    |
| Lead (fechar negócio)        | PATCH /webapp/leads/:id/close_deal    | [ ]    |
| Lead (favoritar)             | PATCH /webapp/leads/:id/favorite      | [ ]    |
| Mensagens do lead            | POST /webapp/leads/:id/messages       | [ ]    |
| Atividades do lead           | POST /webapp/leads/:id/activities     | [ ]    |
| Dashboard                    | GET /webapp/dashboard                 | [ ]    |
| Dados gráficos (JSON)        | GET /webapp/charts/:type              | [ ]    |
| Gestão                       | GET /webapp/company_overviews         | [ ]    |
| Funil Kanban                 | GET /webapp/leads_funnel              | [ ]    |
| Atualizar stage (Kanban)     | PATCH /webapp/leads/:id/move_stage    | [ ]    |
| Usuários                     | GET /webapp/sellers                   | [ ]    |
| Criar usuário                | POST /webapp/sellers                  | [ ]    |
| Módulos WhatsApp             | GET /webapp/c2sbot                    | [ ]    |
| Relatório Geral              | GET /webapp/reports/geral             | [ ]    |
| Relatório Visitas/Fechados   | GET /webapp/reports/visits_and_closed | [ ]    |
| Relatório Desempenho         | GET /webapp/reports/performance       | [ ]    |
| Relatório por Origem         | GET /webapp/reports/by_source         | [ ]    |
| Relatório por Tipo           | GET /webapp/reports/by_type           | [ ]    |
| Relatório de Leads           | GET /webapp/reports/leads             | [ ]    |
| Relatório de Uso             | GET /webapp/reports/usage             | [ ]    |
| Relatório por Imóvel         | GET /webapp/reports/by_property       | [ ]    |
| Distribuição (filas)         | GET /webapp/distribution_lines        | [ ]    |
| Reordenar filas              | PATCH /webapp/distribution_lines/reorder | [ ]    |
| Toggle fila                  | PATCH /webapp/distribution_lines/:id/toggle | [ ]    |
| Bolsão                       | GET /webapp/bucket_leads              | [ ]    |
| Pegar lead do bolsão         | PATCH /webapp/bucket_leads/:id/claim  | [ ]    |
| Integrações                  | GET /webapp/lead_source_integrations  | [ ]    |
| Configurações (ajustes)      | GET /webapp/settings                  | [ ]    |
| Equipes                      | GET /webapp/companies                 | [ ]    |
| Portais/Fontes               | GET /webapp/lead_source_configs       | [ ]    |
| Motivos de arquivamento      | GET /webapp/lost_reason_configs       | [ ]    |
| Alertas                      | GET /webapp/alerts                    | [ ]    |
| Etiquetas                    | GET /webapp/tags                      | [ ]    |
| Auditoria de uso             | GET /webapp/usage_control             | [ ]    |
| Importar leads               | GET /webapp/lead_from_spreadsheet     | [ ]    |
| Trocar usuário               | GET /webapp/set_multi_user            | [ ]    |
| Badge navegação              | GET /webapp/navigation_badge          | [ ]    |
| Webhook Facebook             | POST /webhooks/facebook               | [ ]    |
| Push credentials             | POST /webapp/web_push_credentials     | [ ]    |

## Schema do banco de dados

### companies
| Coluna          | Tipo      | Notas                                         |
|-----------------|-----------|-----------------------------------------------|
| id              | bigint PK |                                               |
| name            | string    | não nulo                                      |
| slug            | string    | único, gerado do name                         |
| settings        | jsonb     | configurações gerais { duplicate_check: true }|
| business_hours  | jsonb     | { mon: {active:true, start:"09:00", end:"18:00"}, ... } |
| created_at      | datetime  |                                               |
| updated_at      | datetime  |                                               |

### sellers (usuários do sistema)
| Coluna               | Tipo      | Notas                              |
|----------------------|-----------|------------------------------------|
| id                   | bigint PK |                                    |
| name                 | string    | não nulo                           |
| username             | string    | único, usado no login              |
| email                | string    | único                              |
| encrypted_password   | string    | Devise                             |
| phone                | string    |                                    |
| role                 | string    | admin / manager / seller           |
| active               | boolean   | default true                       |
| company_id           | bigint FK | índice                             |
| reset_password_token | string    | Devise                             |
| remember_created_at  | datetime  | Devise                             |
| created_at           | datetime  |                                    |
| updated_at           | datetime  |                                    |

### properties (imóveis)
| Coluna       | Tipo      | Notas                                           |
|--------------|-----------|-------------------------------------------------|
| id           | bigint PK |                                                 |
| code         | string    | código do imóvel no sistema da imobiliária      |
| title        | string    | descrição/nome do imóvel                        |
| kind         | string    | apartamento/casa/terreno/comercial/loteamento   |
| rooms        | integer   | número de quartos                               |
| price        | decimal   | valor do imóvel                                 |
| neighborhood | string    | bairro                                          |
| area         | decimal   | área em m²                                     |
| parking      | integer   | vagas de garagem                                |
| company_id   | bigint FK | índice                                          |
| created_at   | datetime  |                                                 |
| updated_at   | datetime  |                                                 |

### leads
| Coluna              | Tipo      | Notas                                                      |
|---------------------|-----------|------------------------------------------------------------|
| id                  | bigint PK |                                                            |
| name                | string    | nome do lead                                               |
| phone               | string    | telefone principal                                         |
| email               | string    |                                                            |
| stage               | string    | novo/em_atendimento/visita_agendada/proposta/fechado/arquivado/bolsao |
| source              | string    | facebook_leads/instagram_leads/whatsapp/importado/manual   |
| interest_type       | string    | venda/aluguel/indefinido (default: indefinido)             |
| value               | decimal   | valor da proposta/negócio                                  |
| metadata            | jsonb     | dados extras: form_name, campaign, origem_extra            |
| is_favorite         | boolean   | default false                                              |
| received_at         | datetime  | quando o lead chegou no sistema                            |
| last_interaction_at | datetime  | última mensagem enviada (direction: out)                   |
| archived_at         | datetime  | quando foi arquivado                                       |
| archive_reason      | string    | motivo do arquivamento                                     |
| seller_id           | bigint FK | índice — corretor responsável                              |
| company_id          | bigint FK | índice                                                     |
| property_id         | bigint FK | índice — imóvel de interesse (nullable)                    |
| created_at          | datetime  |                                                            |
| updated_at          | datetime  |                                                            |

Índices adicionais: [stage], [source], [received_at], [last_interaction_at]

Scopes obrigatórios no model Lead:
  scope :novo,             -> { where(stage: 'novo') }
  scope :em_atendimento,   -> { where(stage: 'em_atendimento') }
  scope :visita_agendada,  -> { where(stage: 'visita_agendada') }
  scope :proposta,         -> { where(stage: 'proposta') }
  scope :fechado,          -> { where(stage: 'fechado') }
  scope :arquivado,        -> { where(stage: 'arquivado') }
  scope :bolsao,           -> { where(stage: 'bolsao') }
  scope :ativo,            -> { where.not(stage: ['arquivado', 'fechado']) }
  scope :favorito,         -> { where(is_favorite: true) }
  scope :nao_interagido,   -> { where(last_interaction_at: nil) }
  scope :com_visita_hoje,  -> (seller_id) { joins(:activities).merge(Activity.visita_hoje(seller_id)) }
  scope :a_fazer,          -> (seller_id) { joins(:activities).merge(Activity.pendentes_do_seller(seller_id)) }

### activities (atividades/tarefas)
| Coluna       | Tipo      | Notas                                                    |
|--------------|-----------|----------------------------------------------------------|
| id           | bigint PK |                                                          |
| kind         | string    | primeiro_contato/retorno/visita/proposta/outro           |
| status       | string    | pendente/concluida/atrasada                              |
| scheduled_at | datetime  | quando deve ser realizada                                |
| completed_at | datetime  | quando foi concluída                                     |
| notes        | text      | observações                                              |
| lead_id      | bigint FK | índice                                                   |
| seller_id    | bigint FK | índice                                                   |
| created_at   | datetime  |                                                          |
| updated_at   | datetime  |                                                          |

Scopes:
  scope :pendente,   -> { where(status: 'pendente') }
  scope :atrasada,   -> { where(status: 'pendente').where('scheduled_at < ?', Time.current) }
  scope :hoje,       -> { where(scheduled_at: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :futuras,    -> { where('scheduled_at > ?', Time.current) }

### messages (mensagens/histórico do lead)
| Coluna     | Tipo      | Notas                                              |
|------------|-----------|----------------------------------------------------|
| id         | bigint PK |                                                    |
| body       | text      | conteúdo da mensagem                               |
| direction  | string    | in (recebida do lead) / out (enviada ao lead)      |
| source     | string    | whatsapp/manual/email/bot/sistema                  |
| sent_at    | datetime  | quando foi enviada/recebida                        |
| lead_id    | bigint FK | índice                                             |
| seller_id  | bigint FK | nullable (sistema pode criar mensagens)            |
| created_at | datetime  |                                                    |

### distribution_queues (filas de distribuição)
| Coluna            | Tipo      | Notas                                         |
|-------------------|-----------|-----------------------------------------------|
| id                | bigint PK |                                               |
| name              | string    | ex: "Fred - Bosque do Carmo"                  |
| priority          | integer   | ordem de verificação (menor = maior prioridade)|
| active            | boolean   | default true                                  |
| rules             | jsonb     | { source: "Facebook Leads", form_name: "BOSQUE DO CARMO", campaign: "" } |
| round_robin_index | integer   | default 0 — controla quem recebe o próximo    |
| company_id        | bigint FK | índice                                        |
| created_at        | datetime  |                                               |
| updated_at        | datetime  |                                               |

### queue_sellers (sellers de cada fila)
| Coluna          | Tipo      | Notas                        |
|-----------------|-----------|------------------------------|
| id              | bigint PK |                              |
| active          | boolean   | default true                 |
| next_to_receive | boolean   | default false                |
| queue_id        | bigint FK | índice                       |
| seller_id       | bigint FK | índice                       |
| created_at      | datetime  |                              |
| updated_at      | datetime  |                              |

### tags (etiquetas)
| Coluna     | Tipo      | Notas          |
|------------|-----------|----------------|
| id         | bigint PK |                |
| name       | string    | ex: "Quente"   |
| color      | string    | hex: "#e74c3c" |
| company_id | bigint FK | índice         |
| created_at | datetime  |                |
| updated_at | datetime  |                |

### lead_tags (pivot)
| Coluna     | Tipo      | Notas  |
|------------|-----------|--------|
| id         | bigint PK |        |
| lead_id    | bigint FK | índice |
| tag_id     | bigint FK | índice |
| created_at | datetime  |        |

Índice único em [lead_id, tag_id]

### proposals (propostas)
| Coluna           | Tipo      | Notas                         |
|------------------|-----------|-------------------------------|
| id               | bigint PK |                               |
| value            | decimal   | valor da proposta             |
| type_negotiation | string    | venda/aluguel                 |
| notes            | text      |                               |
| lead_id          | bigint FK | índice                        |
| seller_id        | bigint FK |                               |
| created_at       | datetime  |                               |
| updated_at       | datetime  |                               |

### lead_audits (log de todas as ações)
| Coluna      | Tipo      | Notas                                              |
|-------------|-----------|----------------------------------------------------|
| id          | bigint PK |                                                    |
| action      | string    | distribuido/mensagem_enviada/atividade_criada/etc  |
| description | text      | descrição legível: "Lead distribuído para João"    |
| metadata    | jsonb     | dados adicionais da ação                           |
| lead_id     | bigint FK | índice                                             |
| seller_id   | bigint FK | nullable                                           |
| created_at  | datetime  | índice                                             |

### lead_source_integrations (integrações de captação)
| Coluna      | Tipo      | Notas                                  |
|-------------|-----------|----------------------------------------|
| id          | bigint PK |                                        |
| source_type | string    | facebook/instagram/email/api           |
| external_id | string    | page_id ou form_id no sistema externo  |
| name        | string    | nome da página/formulário              |
| active      | boolean   | default true                           |
| company_id  | bigint FK | índice                                 |
| seller_id   | bigint FK | seller padrão para essa integração     |
| created_at  | datetime  |                                        |
| updated_at  | datetime  |                                        |

### lost_reason_configs (motivos de arquivamento)
| Coluna     | Tipo      | Notas                              |
|------------|-----------|------------------------------------|
| id         | bigint PK |                                    |
| name       | string    | ex: "Sem interesse", "Comprou outro"|
| company_id | bigint FK | índice                             |
| created_at | datetime  |                                    |
| updated_at | datetime  |                                    |

### push_subscriptions (notificações push)
| Coluna     | Tipo      | Notas                              |
|------------|-----------|------------------------------------|
| id         | bigint PK |                                    |
| endpoint   | text      | URL do endpoint do browser         |
| keys       | jsonb     | { p256dh: "...", auth: "..." }     |
| seller_id  | bigint FK | índice                             |
| created_at | datetime  |                                    |
| updated_at | datetime  |                                    |

## Services obrigatórios

### app/services/distribute_lead.rb
Responsável por toda a lógica de distribuição automática.
Fluxo:
  1. Recebe um lead recém-criado
  2. Carrega filas ativas da company ordenadas por priority ASC
  3. Para cada fila, chama queue.matches?(lead) que verifica rules jsonb
  4. Verifica company.business_open? (horário de funcionamento)
  5. Busca próximo QueueSeller ativo pelo round_robin_index
  6. Atribui lead.seller_id, muda stage para 'em_atendimento'
  7. Cria Activity (kind: 'primeiro_contato', status: 'pendente', scheduled_at: 10.min.from_now)
  8. Registra LeadAudit
  9. Envia push notification (SendPushNotification service)
  10. Avança round_robin_index da fila
  11. Se nenhuma fila bater → lead.stage = 'bolsao'

### app/services/create_lead.rb
  - Valida duplicata por telefone na mesma company
  - Cria o lead com received_at = Time.current
  - Cria mensagem inicial (direction: 'in', source: igual ao lead.source)
  - Chama DistributeLead.call(lead)
  - Registra LeadAudit(action: 'criado')

### app/services/archive_lead.rb
  - Muda stage para 'arquivado'
  - Salva archive_reason e archived_at
  - Registra LeadAudit(action: 'arquivado')
  - Cancela atividades pendentes

### app/services/close_lead_deal.rb
  - Muda stage para 'fechado'
  - Salva value da proposta
  - Registra LeadAudit(action: 'negocio_fechado')

### app/services/send_push_notification.rb
  - Busca PushSubscriptions do seller
  - Envia via FCM ou Web Push gem
  - Payload: { title: "Novo lead!", body: lead.name, url: "/webapp/leads/#{lead.id}" }

## Jobs obrigatórios

### app/jobs/distribute_lead_job.rb
  Chama DistributeLead.call(lead) em background

### app/jobs/bucket_lead_check_job.rb
  Roda a cada 1 hora via Sidekiq-Cron
  Busca leads em_atendimento sem interação por X horas
  Move para bolsao e registra auditoria

### app/jobs/overdue_activity_job.rb
  Roda a cada 30 minutos
  Busca activities pendentes com scheduled_at < Time.current
  Atualiza status para 'atrasada'

### app/jobs/export_report_job.rb
  Gera CSV de relatório e envia por email ao seller

## Channels ActionCable

### app/channels/lead_channel.rb
  stream_for lead
  Broadcast quando: nova mensagem, nova atividade, mudança de stage

### app/channels/notifications_channel.rb
  stream_for seller
  Broadcast quando: novo lead distribuído (atualiza badge sidebar)

## Fluxo de uma mensagem recebida do WhatsApp
  1. POST /webhooks/whatsapp recebe payload
  2. Extrai número de telefone e mensagem
  3. Busca Lead por telefone na company correta
  4. Se não existe → CreateLead.call(...)
  5. Cria Message(direction: 'in', source: 'whatsapp')
  6. Atualiza lead.last_interaction_at (somente mensagens 'out' atualizam)
  7. Broadcast via LeadChannel para seller aberto nessa tela
  8. Registra LeadAudit

## Fluxo de uma mensagem enviada pelo corretor
  1. Corretor digita no chat e clica enviar
  2. POST /webapp/leads/:id/messages com body
  3. Cria Message(direction: 'out', source: 'manual', seller_id: current_seller.id)
  4. Atualiza lead.last_interaction_at = Time.current
  5. Se stage == 'novo' → muda para 'em_atendimento'
  6. Broadcast via LeadChannel (mostra para outros sellers na tela)
  7. Registra LeadAudit(action: 'mensagem_enviada')
EOF
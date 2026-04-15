class Webapp::LeadsFunnelController < Webapp::BaseController
  KANBAN_STAGES = [
    { key: 'novo',            label: 'Novo',            color: '#8B1A2F' },
    { key: 'em_atendimento',  label: 'Em Atendimento',  color: '#A8243F' },
    { key: 'visita_agendada', label: 'Visita Agendada', color: '#D4A017' },
    { key: 'proposta',        label: 'Proposta',        color: '#1A5276' },
    { key: 'fechado',         label: 'Fechado',         color: '#2E7D4F' },
    { key: 'bolsao',          label: 'Bolsão',          color: '#6B2A8A' },
    { key: 'arquivado',       label: 'Arquivado',       color: '#4A1525' },
  ].freeze

  def index
    base = current_company.leads.ativo

    # Filtros
    base = base.where(seller_id: params[:seller_id]) if params[:seller_id].present?
    base = base.where(source: params[:source])       if params[:source].present?

    case params[:period]
    when 'hoje'
      base = base.where(received_at: Time.current.beginning_of_day..Time.current.end_of_day)
    when 'semana'
      base = base.where(received_at: 1.week.ago..Time.current)
    when 'mes'
      base = base.where(received_at: 1.month.ago..Time.current)
    end

    @stages_data = KANBAN_STAGES.map do |stage_config|
      leads = base.where(stage: stage_config[:key])
                  .includes(:seller, :property, :activities)
                  .order(received_at: :desc)
                  .limit(50)
      total_value = leads.sum(:value)
      {
        config:      stage_config,
        leads:       leads,
        count:       base.where(stage: stage_config[:key]).count,
        total_value: total_value
      }
    end

    @sellers = current_company.sellers.active.order(:name)
    @period  = params[:period] || 'todos'
  end
end

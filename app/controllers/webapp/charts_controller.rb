class Webapp::ChartsController < Webapp::BaseController
  def show
    data = case params[:type]
           when 'leads_timeline' then leads_timeline_data
           when 'leads_by_stage' then leads_by_stage_data
           when 'leads_by_origin' then leads_by_origin_data
           when 'seller_ranking' then seller_ranking_data
           else { labels: [], datasets: [] }
           end
    render json: data
  end

  private

  def leads_timeline_data
    days = (params[:days] || 30).to_i
    data = (days.days.ago.to_date..Date.today).map do |date|
      count = current_company.leads.where(
        received_at: date.beginning_of_day..date.end_of_day
      ).count
      { date: date.strftime('%d/%m'), count: count }
    end
    {
      labels:   data.map { |d| d[:date] },
      datasets: [{
        label:           'Leads recebidos',
        data:            data.map { |d| d[:count] },
        borderColor:     '#8B1A2F',
        backgroundColor: 'rgba(139,26,47,0.15)',
        fill:            true,
        tension:         0.4
      }]
    }
  end

  def leads_by_stage_data
    stage_labels = {
      'novo' => 'Novo', 'em_atendimento' => 'Em Atendimento',
      'visita_agendada' => 'Visita', 'proposta' => 'Proposta',
      'fechado' => 'Fechado', 'bolsao' => 'Bolsão'
    }
    counts = current_company.leads.ativo.group(:stage).count
    colors = %w[#8B1A2F #A8243F #D4A017 #1A5276 #2E7D4F #6B2A8A]
    labels = stage_labels.keys.map { |k| stage_labels[k] }
    values = stage_labels.keys.map { |k| counts[k] || 0 }
    {
      labels:   labels,
      datasets: [{
        data:            values,
        backgroundColor: colors,
        borderWidth:     0
      }]
    }
  end

  def leads_by_origin_data
    source_labels = {
      'facebook_leads' => 'Facebook Leads', 'instagram_leads' => 'Instagram',
      'whatsapp' => 'WhatsApp', 'manual' => 'Manual', 'importado' => 'Importado'
    }
    counts = current_company.leads.where(received_at: 30.days.ago..Time.current).group(:source).count
    colors = %w[#8B1A2F #A8243F #C4566A #D4A0AC #6B2A3A]
    {
      labels:   source_labels.values,
      datasets: [{
        label:           'Leads',
        data:            source_labels.keys.map { |k| counts[k] || 0 },
        backgroundColor: colors,
        borderWidth:     0,
        borderRadius:    4
      }]
    }
  end

  def seller_ranking_data
    sellers = current_company.sellers.active.order(:name)
    {
      labels: sellers.map(&:name),
      datasets: [
        {
          label:           'Total leads',
          data:            sellers.map { |s| s.leads.where(received_at: 30.days.ago..Time.current).count },
          backgroundColor: 'rgba(139,26,47,0.6)',
          borderColor:     '#8B1A2F',
          borderWidth:     1
        },
        {
          label:           'Fechados',
          data:            sellers.map { |s| s.leads.where(received_at: 30.days.ago..Time.current, stage: 'fechado').count },
          backgroundColor: 'rgba(46,125,79,0.6)',
          borderColor:     '#2E7D4F',
          borderWidth:     1
        }
      ]
    }
  end
end

class DistributeLeadJob < ApplicationJob
  queue_as :default

  def perform(lead_id)
    lead = Lead.find_by(id: lead_id)
    return unless lead

    queues = lead.company.distribution_queues.ativas
    queues.each do |queue|
      next unless queue.matches?(lead)
      seller = queue.next_seller
      next unless seller

      lead.update!(seller: seller, stage: 'em_atendimento')
      lead.activities.create!(
        kind:         'primeiro_contato',
        status:       'pendente',
        scheduled_at: 10.minutes.from_now,
        seller:       seller
      )
      lead.lead_audits.create!(
        action:      'distribuido',
        description: "Lead distribuído para #{seller.name} via fila '#{queue.name}'"
      )
      return
    end

    # Nenhuma fila bateu → bolsão
    lead.update!(stage: 'bolsao') if lead.stage == 'novo'
  end
end

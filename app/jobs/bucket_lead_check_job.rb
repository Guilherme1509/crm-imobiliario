class BucketLeadCheckJob < ApplicationJob
  queue_as :default

  def perform
    Company.find_each do |company|
      bucket_hours = (company.settings&.dig("bucket_hours") || 48).to_i
      cutoff = bucket_hours.hours.ago

      leads = company.leads.em_atendimento.where(
        "last_interaction_at IS NULL OR last_interaction_at < ?", cutoff
      )

      leads.find_each do |lead|
        lead.update!(stage: "bolsao")
        LeadAudit.create!(
          lead: lead,
          action: "enviado_bolsao",
          description: "Sem interação há #{bucket_hours}h, enviado ao Bolsão automaticamente"
        )
      end
    end
  end
end

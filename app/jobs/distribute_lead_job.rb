class DistributeLeadJob < ApplicationJob
  queue_as :default

  def perform(lead_id)
    lead = Lead.find_by(id: lead_id)
    return unless lead
    DistributeLead.call(lead)
  end
end

class DistributionChannel < ApplicationCable::Channel
  def subscribed
    company = Company.find_by(id: params[:company_id])
    reject unless company
    stream_from "distribution_company_#{company.id}"
  end

  def unsubscribed
    stop_all_streams
  end

  # Transmite novo lead para todos os sellers da company
  def self.broadcast_to_company(company_id, payload)
    ActionCable.server.broadcast("distribution_company_#{company_id}", payload)
  end
end

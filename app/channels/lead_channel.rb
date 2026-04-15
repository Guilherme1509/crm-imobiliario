class LeadChannel < ApplicationCable::Channel
  def subscribed
    lead = Lead.find_by(id: params[:lead_id])
    reject unless lead
    stream_for lead
  end

  def unsubscribed
    stop_all_streams
  end

  # Transmite evento para todos na página do lead
  def self.broadcast_to_lead(lead, payload)
    broadcast_to(lead, payload)
  end
end

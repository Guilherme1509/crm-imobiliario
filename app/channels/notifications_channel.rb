class NotificationsChannel < ApplicationCable::Channel
  def subscribed
    stream_for current_seller
  end

  def unsubscribed
    stop_all_streams
  end

  # Transmite uma notificação para um seller específico
  def self.broadcast_to_seller(seller, payload)
    broadcast_to(seller, payload)
  end
end

class SendPushNotificationJob < ApplicationJob
  queue_as :notifications

  def perform(seller_id, title, body, url = nil)
    seller = Seller.find_by(id: seller_id)
    return unless seller

    SendPushNotificationService.call(seller, title: title, body: body, url: url)
  end
end

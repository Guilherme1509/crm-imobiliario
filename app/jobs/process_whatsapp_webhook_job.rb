class ProcessWhatsappWebhookJob < ApplicationJob
  queue_as :webhooks

  def perform(payload_json, company_id)
    payload = JSON.parse(payload_json) rescue {}
    ProcessWhatsappMessageService.call(payload, company_id)
  end
end

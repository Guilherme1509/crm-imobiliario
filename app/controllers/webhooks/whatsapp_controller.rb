class Webhooks::WhatsappController < ApplicationController
  skip_before_action :verify_authenticity_token

  # GET /webhooks/whatsapp — Meta webhook verification
  def verify
    config = find_config_by_phone_or_token

    if params["hub.mode"] == "subscribe" &&
       config &&
       params["hub.verify_token"] == config.webhook_verify_token
      render plain: params["hub.challenge"]
    else
      head :forbidden
    end
  end

  # POST /webhooks/whatsapp — receives incoming messages
  def receive
    # Respond 200 immediately (Meta requirement)
    head :ok

    payload = JSON.parse(request.body.read) rescue {}
    return if payload.blank?

    # Identify company by phone_number_id
    phone_number_id = payload.dig("entry", 0, "changes", 0, "value", "metadata", "phone_number_id")
    config = WhatsappConfig.find_by(phone_number_id: phone_number_id, is_active: true)
    return unless config

    # Process in background
    ProcessWhatsappWebhookJob.perform_later(payload.to_json, config.company_id)
  end

  private

  def find_config_by_phone_or_token
    WhatsappConfig.find_by(webhook_verify_token: params["hub.verify_token"])
  end
end

class SendWhatsappMessageService
  API_VERSION = "v19.0"
  API_BASE    = "https://graph.facebook.com"

  def initialize(lead, message_text, seller)
    @lead         = lead
    @message_text = message_text
    @seller       = seller
    @config       = WhatsappConfig.find_by(company: lead.company, is_active: true)
  end

  def self.call(lead, message_text, seller) = new(lead, message_text, seller).call

  # Marks a message as read on WhatsApp
  def self.mark_read(message_id, config)
    uri  = URI("#{API_BASE}/#{API_VERSION}/#{config.phone_number_id}/messages")
    body = {
      messaging_product: "whatsapp",
      status:            "read",
      message_id:        message_id
    }
    send_request(uri, body, config.access_token)
  rescue => e
    Rails.logger.warn "[WhatsApp] Não foi possível marcar como lida: #{e.message}"
  end

  def call
    return error_result("Configuração WhatsApp não encontrada ou inativa") unless @config&.active?

    uri  = URI("#{API_BASE}/#{API_VERSION}/#{@config.phone_number_id}/messages")
    body = {
      messaging_product: "whatsapp",
      recipient_type:    "individual",
      to:                @lead.phone.gsub(/\D/, ""),
      type:              "text",
      text:              { preview_url: false, body: @message_text }
    }

    response = self.class.send_request(uri, body, @config.access_token)

    if response.is_a?(Net::HTTPSuccess)
      Message.create!(
        lead:      @lead,
        seller:    @seller,
        body:      @message_text,
        direction: "out",
        source:    "whatsapp",
        sent_at:   Time.current
      )
      LeadAudit.create!(
        lead:        @lead,
        seller:      @seller,
        action:      "mensagem_enviada",
        description: "Mensagem enviada via WhatsApp: #{@message_text.truncate(80)}"
      )
      { success: true }
    else
      error_result("API retornou #{response.code}: #{response.body.truncate(200)}")
    end
  end

  private

  def self.send_request(uri, body, token)
    http          = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl  = true
    request       = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{token}"
    request["Content-Type"]  = "application/json"
    request.body  = body.to_json
    http.request(request)
  end

  def error_result(msg)
    Rails.logger.error "[WhatsApp] #{msg} (lead_id: #{@lead.id})"
    LeadAudit.create!(
      lead:        @lead,
      action:      "erro_whatsapp",
      description: "Falha ao enviar WhatsApp: #{msg}"
    )
    { success: false, error: msg }
  end
end

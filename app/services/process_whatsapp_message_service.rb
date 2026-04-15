class ProcessWhatsappMessageService
  def initialize(payload, company_id)
    @payload    = payload
    @company_id = company_id
    @company    = Company.find_by(id: company_id)
  end

  def self.call(payload, company_id) = new(payload, company_id).call

  def call
    return unless @company

    messages = extract_messages
    messages.each { |msg_data| process_message(msg_data) }
  end

  private

  def extract_messages
    @payload.dig("entry", 0, "changes", 0, "value", "messages") || []
  end

  def process_message(msg_data)
    phone   = msg_data["from"]
    text    = msg_data.dig("text", "body") || "[mídia]"
    msg_id  = msg_data["id"]
    sent_at = Time.at(msg_data["timestamp"].to_i)

    lead = find_lead_by_phone(phone)

    if lead
      create_message(lead, text, sent_at, msg_id)
      mark_as_read(msg_id, lead)
    else
      create_new_lead(phone, text, sent_at)
    end
  end

  def find_lead_by_phone(phone)
    # Try with and without country code (55)
    normalized = phone.gsub(/\D/, "").last(11)
    @company.leads.where("REGEXP_REPLACE(phone, '[^0-9]', '', 'g') LIKE ?", "%#{normalized}%").first
  end

  def create_message(lead, text, sent_at, external_id)
    # Check for duplicate by scanning recent messages with same body and direction
    duplicate = lead.messages
                    .where(direction: "in", source: "whatsapp")
                    .where("sent_at = ?", sent_at)
                    .where(body: text)
                    .exists?
    return if duplicate

    Message.create!(
      lead:      lead,
      body:      text,
      direction: "in",
      source:    "whatsapp",
      sent_at:   sent_at
    )

    LeadAudit.create!(
      lead:        lead,
      action:      "mensagem_recebida",
      description: "Mensagem recebida via WhatsApp: #{text.truncate(80)}"
    )
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "[WhatsApp] Erro ao criar mensagem: #{e.message}"
  end

  def create_new_lead(phone, first_message, received_at)
    lead = @company.leads.create!(
      name:        "WhatsApp #{phone.last(4)}",
      phone:       phone,
      source:      "whatsapp",
      stage:       "novo",
      received_at: received_at
    )

    Message.create!(
      lead:      lead,
      body:      first_message,
      direction: "in",
      source:    "whatsapp",
      sent_at:   received_at
    )

    DistributeLeadJob.perform_later(lead.id)
    lead
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "[WhatsApp] Erro ao criar lead: #{e.message}"
    nil
  end

  def mark_as_read(msg_id, lead)
    config = WhatsappConfig.find_by(company: @company, is_active: true)
    return unless config&.access_token.present?

    SendWhatsappMessageService.mark_read(msg_id, config)
  end
end

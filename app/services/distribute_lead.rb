# frozen_string_literal: true

class DistributeLead
  Result = Struct.new(:success?, :seller, :queue)

  def self.call(lead) = new(lead).call

  def initialize(lead)
    @lead    = lead
    @company = lead.company
  end

  def call
    unless @company.business_open?
      send_to_bucket("Fora do horário de funcionamento")
      return Result.new(false, nil, nil)
    end

    @company.distribution_queues.ativas.each do |queue|
      next unless queue.matches?(@lead)
      seller = queue.next_seller
      next if seller.nil?

      assign_lead(seller, queue)
      return Result.new(true, seller, queue)
    end

    send_to_bucket("Nenhuma fila correspondeu às regras")
    Result.new(false, nil, nil)
  end

  private

  def assign_lead(seller, queue)
    @lead.update!(seller_id: seller.id, stage: "em_atendimento")
    Activity.create!(
      lead: @lead, seller: seller,
      kind: "primeiro_contato", status: "pendente",
      scheduled_at: 10.minutes.from_now,
      notes: "Primeiro contato automático via fila: #{queue.name}"
    )
    LeadAudit.create!(
      lead: @lead, seller: seller,
      action: "distribuido",
      description: "Lead distribuído para #{seller.name} via fila '#{queue.name}'"
    )

    # Transmite via ActionCable para todos os sellers da company
    DistributionChannel.broadcast_to_company(
      @company.id,
      {
        type:      "new_lead",
        lead_id:   @lead.id,
        seller_id: seller.id,
        lead_name: @lead.name,
        origin:    @lead.source
      }
    )
  end

  def send_to_bucket(reason)
    @lead.update!(stage: "bolsao")
    LeadAudit.create!(
      lead: @lead,
      action: "enviado_bolsao",
      description: "Lead enviado ao Bolsão — #{reason}"
    )
  end
end

class CloseLeadDeal
  Result = Struct.new(:success?, :proposal, :errors)

  def self.call(lead, value, type_negotiation, seller)
    new(lead, value, type_negotiation, seller).call
  end

  def initialize(lead, value, type_negotiation, seller)
    @lead             = lead
    @value            = value.to_f
    @type_negotiation = type_negotiation
    @seller           = seller
  end

  def call
    @lead.stage = 'fechado'
    unless @lead.save
      return Result.new(false, nil, @lead.errors.full_messages)
    end

    proposal = create_proposal
    create_audit

    Result.new(true, proposal, [])
  rescue => e
    Result.new(false, nil, [e.message])
  end

  private

  def create_proposal
    @lead.proposals.create!(
      value:            @value,
      type_negotiation: @type_negotiation,
      seller_id:        @seller&.id
    )
  end

  def create_audit
    formatted = ActionController::Base.helpers.number_to_currency(@value, unit: "R$ ", separator: ",", delimiter: ".")
    @lead.lead_audits.create!(
      action:      'negocio_fechado',
      description: "Negócio fechado — valor: #{formatted}",
      seller_id:   @seller&.id
    )
  end
end

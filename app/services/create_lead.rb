class CreateLead
  Result = Struct.new(:success?, :lead, :errors)

  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @name          = params[:name]
    @phone         = params[:phone]&.gsub(/\D/, '')
    @email         = params[:email]
    @source        = params[:source]
    @interest_type = params[:interest_type] || 'indefinido'
    @property_id   = params[:property_id]
    @seller_id     = params[:seller_id]
    @company       = params[:company]
    @metadata      = params[:metadata] || {}
  end

  def call
    if duplicate?
      return Result.new(false, nil, ["Já existe um lead com esse telefone nesta equipe."])
    end

    lead = build_lead
    unless lead.save
      return Result.new(false, lead, lead.errors.full_messages)
    end

    create_initial_message(lead)
    schedule_distribution(lead)

    Result.new(true, lead, [])
  rescue => e
    Result.new(false, nil, [e.message])
  end

  private

  def duplicate?
    return false if @phone.blank?
    @company.leads.where(phone: @phone).exists?
  end

  def build_lead
    @company.leads.new(
      name:          @name,
      phone:         @phone,
      email:         @email,
      source:        @source,
      interest_type: @interest_type,
      property_id:   @property_id.presence,
      seller_id:     @seller_id.presence,
      stage:         'novo',
      received_at:   Time.current,
      metadata:      @metadata
    )
  end

  def create_initial_message(lead)
    lead.messages.create!(
      body:      "Lead recebido via #{lead.source || 'manual'}",
      direction: 'in',
      source:    lead.source || 'sistema',
      sent_at:   Time.current
    )
  end

  def schedule_distribution(lead)
    return if @seller_id.present?
    DistributeLeadJob.perform_later(lead.id)
  end
end

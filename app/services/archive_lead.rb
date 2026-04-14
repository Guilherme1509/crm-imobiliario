class ArchiveLead
  Result = Struct.new(:success?, :errors)

  def self.call(lead, reason, seller)
    new(lead, reason, seller).call
  end

  def initialize(lead, reason, seller)
    @lead   = lead
    @reason = reason
    @seller = seller
  end

  def call
    @lead.assign_attributes(
      stage:          'arquivado',
      archive_reason: @reason,
      archived_at:    Time.current
    )

    unless @lead.save
      return Result.new(false, @lead.errors.full_messages)
    end

    cancel_pending_activities
    create_audit

    Result.new(true, [])
  rescue => e
    Result.new(false, [e.message])
  end

  private

  def cancel_pending_activities
    @lead.activities.pendente.update_all(status: 'cancelada')
  end

  def create_audit
    @lead.lead_audits.create!(
      action:      'arquivado',
      description: "Lead arquivado — motivo: #{@reason}",
      seller_id:   @seller&.id
    )
  end
end

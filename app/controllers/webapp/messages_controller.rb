class Webapp::MessagesController < Webapp::BaseController
  before_action :set_lead

  def create
    @message = @lead.messages.build(
      body:      message_params[:body],
      direction: 'out',
      source:    'manual',
      sent_at:   Time.current,
      seller:    current_seller
    )

    if @message.save
      @lead.update(stage: 'em_atendimento') if @lead.stage == 'novo'

      @lead.lead_audits.create!(
        action:      'mensagem_enviada',
        description: "Mensagem enviada: \"#{@message.body.truncate(60)}\"",
        seller_id:   current_seller.id
      )

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to webapp_lead_path(@lead) }
      end
    else
      respond_to do |format|
        format.html { redirect_back fallback_location: webapp_lead_path(@lead), alert: @message.errors.full_messages.join(', ') }
      end
    end
  end

  private

  def set_lead
    @lead = current_company.leads.find(params[:lead_id])
  end

  def message_params
    params.require(:message).permit(:body)
  end
end

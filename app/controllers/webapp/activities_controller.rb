class Webapp::ActivitiesController < Webapp::BaseController
  before_action :set_lead

  def create
    @activity = @lead.activities.build(
      kind:         activity_params[:kind],
      status:       'pendente',
      scheduled_at: activity_params[:scheduled_at],
      notes:        activity_params[:notes],
      seller:       current_seller
    )

    if @activity.save
      formatted_date = @activity.scheduled_at.strftime('%d/%m/%Y %H:%M')
      @lead.lead_audits.create!(
        action:      'atividade_criada',
        description: "Atividade '#{@activity.kind}' agendada para #{formatted_date}",
        seller_id:   current_seller.id
      )

      @current_activity = @lead.activities.pendente.order(:scheduled_at).first

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to webapp_lead_path(@lead) }
      end
    else
      respond_to do |format|
        format.html { redirect_back fallback_location: webapp_lead_path(@lead), alert: @activity.errors.full_messages.join(', ') }
      end
    end
  end

  private

  def set_lead
    @lead = current_company.leads.find(params[:lead_id])
  end

  def activity_params
    params.require(:activity).permit(:kind, :scheduled_at, :notes)
  end
end

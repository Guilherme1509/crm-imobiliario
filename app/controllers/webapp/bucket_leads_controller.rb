class Webapp::BucketLeadsController < Webapp::BaseController
  def index
    scope = current_company.leads.bolsao.order(received_at: :asc)
    @pagy, @leads = pagy(scope, limit: 25)
    @total_bucket = current_company.leads.bolsao.count
  end

  def claim
    lead = current_company.leads.bolsao.find(params[:id])
    lead.update!(seller_id: current_seller.id, stage: "em_atendimento")
    Activity.create!(
      lead: lead, seller: current_seller,
      kind: "primeiro_contato", status: "pendente",
      scheduled_at: 10.minutes.from_now,
      notes: "Primeiro contato — lead retirado do Bolsão"
    )
    LeadAudit.create!(
      lead: lead, seller: current_seller,
      action: "pego_do_bolsao",
      description: "Lead retirado do Bolsão por #{current_seller.name}"
    )
    redirect_to webapp_lead_path(lead), notice: "Lead adicionado à sua carteira!"
  end
end

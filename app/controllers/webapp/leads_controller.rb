class Webapp::LeadsController < Webapp::BaseController
  before_action :set_lead, only: %i[show update archive close_deal propose favorite move_stage]

  # GET /webapp/leads
  def index
    @tab    = params[:tab] || 'todos'
    base    = current_company.leads.ativo

    # Search — reorder(nil) removes pg_search rank ordering that conflicts with DISTINCT
    base = base.search_by_name_or_phone(params[:search]).reorder(nil) if params[:search].present?

    # Tab
    @leads_scope = apply_tab(base)

    # Filters
    @leads_scope = apply_filters(@leads_scope)

    # Sort
    @leads_scope = apply_sort(@leads_scope)

    # Tab counters (always over ativo, not filtered)
    base_counts = current_company.leads.ativo
    @count_a_fazer   = leads_a_fazer(base_counts).distinct.count
    @count_visitas   = leads_visitas(base_counts).distinct.count
    @count_futuras   = leads_futuras(base_counts).distinct.count
    @count_favoritos = base_counts.favorito.count
    @count_todos     = base_counts.count

    @pagy, @leads = pagy(@leads_scope.distinct, limit: 25)

    @sellers   = current_company.sellers.active.order(:name)
    @tags      = current_company.tags.order(:name)
  end

  # GET /webapp/leads/:id
  def show
    @messages         = @lead.messages.order(sent_at: :asc, created_at: :asc)
    @current_activity = @lead.activities.pendente.order(:scheduled_at).first
    @all_activities   = @lead.activities.order(scheduled_at: :desc)
    @audits           = @lead.lead_audits.order(created_at: :desc).limit(10)
    @lost_reasons     = current_company.lost_reason_configs.order(:name)
    @tags             = current_company.tags.order(:name)
    @sellers          = current_company.sellers.active.order(:name)
    @properties       = current_company.properties.order(:title)
  end

  # GET /webapp/leads/new
  def new
    @properties = current_company.properties.order(:title)
    @sellers    = current_company.sellers.active.order(:name)
  end

  # POST /webapp/leads
  def create
    result = CreateLead.call(
      name:          lead_params[:name],
      phone:         lead_params[:phone],
      email:         lead_params[:email],
      source:        lead_params[:source],
      interest_type: lead_params[:interest_type],
      property_id:   lead_params[:property_id],
      seller_id:     lead_params[:seller_id],
      company:       current_company,
      metadata:      {}
    )

    if result.success?
      redirect_to webapp_lead_path(result.lead), notice: "Lead criado com sucesso!"
    else
      flash[:alert] = result.errors.join(', ')
      redirect_to webapp_leads_path
    end
  end

  # PATCH /webapp/leads/:id
  def update
    if @lead.update(lead_update_params)
      respond_to do |format|
        format.json { render json: { ok: true } }
        format.html { redirect_to webapp_lead_path(@lead), notice: "Lead atualizado." }
      end
    else
      respond_to do |format|
        format.json { render json: { errors: @lead.errors.full_messages }, status: :unprocessable_entity }
        format.html { redirect_back fallback_location: webapp_lead_path(@lead) }
      end
    end
  end

  # PATCH /webapp/leads/:id/archive
  def archive
    result = ArchiveLead.call(@lead, params[:archive_reason], current_seller)
    if result.success?
      redirect_to webapp_leads_path, notice: "Lead arquivado."
    else
      redirect_back fallback_location: webapp_lead_path(@lead), alert: result.errors.join(', ')
    end
  end

  # PATCH /webapp/leads/:id/close_deal
  def close_deal
    result = CloseLeadDeal.call(@lead, params[:value], params[:type_negotiation], current_seller)
    if result.success?
      redirect_to webapp_lead_path(@lead), notice: "Negócio fechado com sucesso!"
    else
      redirect_back fallback_location: webapp_lead_path(@lead), alert: result.errors.join(', ')
    end
  end

  # PATCH /webapp/leads/:id/propose
  def propose
    @lead.update(stage: 'proposta')
    @lead.proposals.create(
      value:            params[:value].to_f,
      type_negotiation: params[:type_negotiation],
      seller_id:        current_seller&.id
    )
    @lead.lead_audits.create(
      action:      'proposta_cadastrada',
      description: "Proposta cadastrada — valor: #{ActionController::Base.helpers.number_to_currency(params[:value].to_f, unit: 'R$ ', separator: ',', delimiter: '.')}",
      seller_id:   current_seller&.id
    )
    redirect_to webapp_lead_path(@lead), notice: "Proposta cadastrada com sucesso!"
  end

  # PATCH /webapp/leads/:id/favorite
  def favorite
    @lead.update(is_favorite: !@lead.is_favorite?)
    respond_to do |format|
      format.json { render json: { is_favorite: @lead.is_favorite? } }
      format.html { redirect_back fallback_location: webapp_lead_path(@lead) }
    end
  end

  # PATCH /webapp/leads/:id/move_stage
  def move_stage
    @lead.update(stage: params[:stage])
    respond_to do |format|
      format.json { render json: { stage: @lead.stage } }
      format.html { redirect_back fallback_location: webapp_leads_path }
    end
  end

  # POST /webapp/leads/bulk_action
  def bulk_action
    leads = current_company.leads.where(id: params[:lead_ids])
    count = leads.count

    case params[:action_type]
    when 'archive'
      leads.each { |l| ArchiveLead.call(l, params[:archive_reason].presence || 'Arquivamento em lote', current_seller) }
      redirect_to webapp_leads_path, notice: "#{count} lead(s) arquivado(s)."
    when 'tag'
      tag = current_company.tags.find_by(id: params[:tag_id])
      if tag
        leads.each { |l| LeadTag.find_or_create_by(lead: l, tag: tag) }
        redirect_to webapp_leads_path, notice: "Etiqueta '#{tag.name}' aplicada a #{count} lead(s)."
      else
        redirect_to webapp_leads_path, alert: "Etiqueta não encontrada."
      end
    else
      redirect_to webapp_leads_path, alert: "Ação desconhecida."
    end
  end

  private

  def set_lead
    @lead = current_company.leads.find(params[:id])
  end

  def lead_params
    params.require(:lead).permit(:name, :phone, :email, :source, :interest_type, :property_id, :seller_id)
  end

  def lead_update_params
    params.require(:lead).permit(:notes, :interest_type, :property_id, :seller_id, :stage)
  end

  def apply_tab(base)
    case @tab
    when 'a_fazer'   then leads_a_fazer(base)
    when 'visitas'   then leads_visitas(base)
    when 'futuras'   then leads_futuras(base)
    when 'favoritos' then base.favorito
    else                  base
    end
  end

  def leads_a_fazer(base)
    base.joins(:activities)
        .merge(Activity.pendente.where(seller: current_seller))
  end

  def leads_visitas(base)
    base.joins(:activities)
        .merge(Activity.where(kind: 'visita', status: 'pendente')
                       .where(scheduled_at: Time.current..7.days.from_now))
  end

  def leads_futuras(base)
    base.joins(:activities)
        .merge(Activity.futuras)
  end

  def apply_filters(scope)
    scope = scope.where(source:    params[:source])    if params[:source].present?
    scope = scope.where(stage:     params[:stage])     if params[:stage].present?
    scope = scope.where(seller_id: params[:seller_id]) if params[:seller_id].present?

    if params[:tag_id].present?
      scope = scope.joins(:lead_tags).where(lead_tags: { tag_id: params[:tag_id] })
    end

    case params[:period]
    when 'today'
      scope = scope.where(received_at: Time.current.beginning_of_day..Time.current.end_of_day)
    when 'week'
      scope = scope.where(received_at: 1.week.ago..Time.current)
    when 'month'
      scope = scope.where(received_at: 1.month.ago..Time.current)
    when 'custom'
      if params[:date_from].present? && params[:date_to].present?
        scope = scope.where(received_at: params[:date_from].to_date.beginning_of_day..params[:date_to].to_date.end_of_day)
      end
    end

    scope
  end

  def apply_sort(scope)
    case params[:sort]
    when 'antigos'
      scope.order(received_at: :asc)
    when 'proxima_atividade'
      scope.joins("LEFT JOIN activities act_sort ON act_sort.lead_id = leads.id AND act_sort.status = 'pendente'")
           .order("act_sort.scheduled_at ASC NULLS LAST")
    else
      scope.order(received_at: :desc)
    end
  end
end

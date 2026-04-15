class Webapp::DistributionLinesController < Webapp::BaseController
  before_action :set_queue, only: %i[edit update destroy toggle]

  def index
    @tab = params[:tab] || "filas"
    @queues = current_company.distribution_queues.order(:priority)

    # Aba Auditoria
    if @tab == "auditoria"
      audits_scope = LeadAudit.joins(:lead)
                              .where(leads: { company_id: current_company.id })
                              .where(action: %w[distribuido enviado_bolsao])
                              .order(created_at: :desc)
      @pagy, @audits = pagy(audits_scope, limit: 25)
    end

    # Aba Captações
    if @tab == "captacoes"
      @captacoes = current_company.distribution_queues.map do |q|
        leads_count = Lead.where(company: current_company)
                          .where("metadata->>'queue_id' = ? OR metadata->>'queue_name' = ?",
                                 q.id.to_s, q.name)
                          .where(received_at: 30.days.ago..Time.current).count
        { queue: q, count: leads_count }
      end
    end

    # Aba Check-in
    if @tab == "checkin"
      @sellers_status = current_company.sellers.active.order(:name)
    end
  end

  def new
    @queue = current_company.distribution_queues.new
    @sellers = current_company.sellers.active.order(:name)
  end

  def create
    @queue = current_company.distribution_queues.new(queue_params)
    if @queue.save
      sync_sellers(params[:seller_ids] || [])
      redirect_to webapp_distribution_lines_path, notice: "Fila criada com sucesso!"
    else
      @sellers = current_company.sellers.active.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @sellers = current_company.sellers.active.order(:name)
    @selected_seller_ids = @queue.queue_sellers.active.pluck(:seller_id)
  end

  def update
    if @queue.update(queue_params)
      sync_sellers(params[:seller_ids] || [])
      redirect_to webapp_distribution_lines_path, notice: "Fila atualizada com sucesso!"
    else
      @sellers = current_company.sellers.active.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @queue.destroy
    redirect_to webapp_distribution_lines_path, notice: "Fila removida."
  end

  def reorder
    order_data = params[:order] || []
    order_data.each do |item|
      current_company.distribution_queues.find_by(id: item[:id])&.update_column(:priority, item[:priority].to_i)
    end
    render json: { ok: true }
  end

  def toggle
    @queue.update(active: !@queue.active)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "queue_toggle_#{@queue.id}",
          partial: "toggle_switch",
          locals: { queue: @queue }
        )
      end
      format.json { render json: { active: @queue.active } }
      format.html { redirect_to webapp_distribution_lines_path }
    end
  end

  private

  def set_queue
    @queue = current_company.distribution_queues.find(params[:id])
  end

  def queue_params
    params.require(:distribution_queue).permit(:name, :priority, rules: %i[source form_name campaign])
  end

  def sync_sellers(seller_ids)
    seller_ids = seller_ids.map(&:to_i).reject(&:zero?)
    # Desativa todos
    @queue.queue_sellers.update_all(active: false)
    # Ativa/cria os selecionados
    seller_ids.each do |sid|
      qs = @queue.queue_sellers.find_or_initialize_by(seller_id: sid)
      qs.active = true
      qs.save!
    end
  end
end

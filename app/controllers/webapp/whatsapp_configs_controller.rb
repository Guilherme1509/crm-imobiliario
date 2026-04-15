class Webapp::WhatsappConfigsController < Webapp::BaseController
  before_action :require_admin!
  before_action :set_config

  def show
    # Redirect to edit if not yet configured
    redirect_to edit_webapp_whatsapp_config_path if @config.new_record?
  end

  def edit
  end

  def update
    if @config.update(config_params)
      redirect_to webapp_whatsapp_config_path,
                  notice: "Configuração do WhatsApp atualizada com sucesso!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def test_connection
    if @config.active?
      render json: { ok: true, message: "Configuração ativa e válida." }
    else
      render json: { ok: false, message: "WhatsApp não está ativo. Verifique o phone_number_id e access_token." }
    end
  end

  private

  def set_config
    @config = current_company.whatsapp_config || current_company.build_whatsapp_config
  end

  def config_params
    params.require(:whatsapp_config).permit(
      :phone_number_id, :access_token, :business_account_id, :is_active
    )
  end

  def require_admin!
    redirect_to webapp_leads_path, alert: "Acesso restrito a administradores." unless current_seller.role == "admin"
  end
end

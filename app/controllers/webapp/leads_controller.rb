class Webapp::LeadsController < Webapp::BaseController
  def index
    @leads = current_company.leads.recentes
    render plain: "Leads — em breve"
  end
  def show; end
  def create; end
  def update; end
  def archive; end
  def close_deal; end
  def favorite; end
  def move_stage; end
end

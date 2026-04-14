class Webapp::NavigationBadgeController < Webapp::BaseController
  def index
    render json: {
      leads: current_company.leads.novo.count,
      bolsao: current_company.leads.bolsao.count
    }
  end
end

class Webapp::DashboardsController < Webapp::BaseController
  def index
    render plain: "Dashboard — em breve"
  end
end

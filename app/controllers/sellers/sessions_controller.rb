class Sellers::SessionsController < Devise::SessionsController
  layout 'devise'

  protected

  def after_sign_in_path_for(_resource)
    webapp_leads_path
  end
end

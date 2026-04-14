class Webapp::BaseController < ApplicationController
  include Pagy::Method

  before_action :authenticate_seller!
  before_action :set_current_company
  helper_method :current_company

  private

  def set_current_company
    @current_company = current_seller.company
  end

  def current_company
    @current_company
  end
end

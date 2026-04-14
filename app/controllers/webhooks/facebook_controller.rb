class Webhooks::FacebookController < ApplicationController
  skip_before_action :verify_authenticity_token
  def verify;  render plain: params[:hub_challenge]; end
  def receive; head :ok; end
end

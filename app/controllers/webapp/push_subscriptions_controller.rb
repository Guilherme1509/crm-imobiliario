class Webapp::PushSubscriptionsController < Webapp::BaseController
  def create; render json: { ok: true }; end
end

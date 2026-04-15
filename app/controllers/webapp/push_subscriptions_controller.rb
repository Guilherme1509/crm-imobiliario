class Webapp::PushSubscriptionsController < Webapp::BaseController
  skip_before_action :verify_authenticity_token, only: [:create]

  def create
    data = JSON.parse(request.body.read) rescue params.to_unsafe_h

    endpoint = data["endpoint"] || data[:endpoint]
    keys     = data["keys"] || data[:keys] || {}

    return head :bad_request unless endpoint.present?

    sub = current_seller.push_subscriptions.find_or_initialize_by(endpoint: endpoint)
    sub.assign_attributes(keys: keys)

    if sub.save
      head :created
    else
      head :unprocessable_entity
    end
  end

  def destroy
    sub = current_seller.push_subscriptions.find_by(id: params[:id])
    sub&.destroy
    head :no_content
  end
end

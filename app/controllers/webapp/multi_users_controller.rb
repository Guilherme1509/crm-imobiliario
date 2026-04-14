class Webapp::MultiUsersController < Webapp::BaseController
  def set
    seller = Seller.find_by(id: params[:id])

    if seller.nil? || !seller.active?
      render json: { success: false, error: 'Usuário inválido' }, status: :unprocessable_entity
      return
    end

    session[:active_seller_id] = seller.id
    session[:multi_user_ids] ||= []
    session[:multi_user_ids] << seller.id unless session[:multi_user_ids].include?(seller.id)

    render json: { success: true, username: seller.username }
  end
end

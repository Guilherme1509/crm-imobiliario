module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_seller

    def connect
      self.current_seller = find_verified_seller
    end

    private

    def find_verified_seller
      # Autenticação via session do Devise/Warden
      verified_seller = env["warden"].user(:seller)
      reject_unauthorized_connection unless verified_seller
      verified_seller
    end
  end
end

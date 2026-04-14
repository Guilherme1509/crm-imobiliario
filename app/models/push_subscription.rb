class PushSubscription < ApplicationRecord
  belongs_to :seller

  validates :endpoint, presence: true
end

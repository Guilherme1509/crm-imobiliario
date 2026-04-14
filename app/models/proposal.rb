class Proposal < ApplicationRecord
  belongs_to :lead
  belongs_to :seller, optional: true, class_name: 'Seller', foreign_key: :seller_id

  validates :value, presence: true
end

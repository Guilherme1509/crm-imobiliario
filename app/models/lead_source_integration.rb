class LeadSourceIntegration < ApplicationRecord
  belongs_to :company
  belongs_to :seller, optional: true, class_name: 'Seller', foreign_key: :seller_id

  validates :source_type, :name, presence: true
end

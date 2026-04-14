class LeadAudit < ApplicationRecord
  belongs_to :lead
  belongs_to :seller, optional: true, class_name: 'Seller', foreign_key: :seller_id

  validates :action, presence: true
end

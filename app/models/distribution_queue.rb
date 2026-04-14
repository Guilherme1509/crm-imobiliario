class DistributionQueue < ApplicationRecord
  belongs_to :company
  has_many :queue_sellers, foreign_key: :distribution_queue_id, dependent: :destroy
  has_many :sellers, through: :queue_sellers

  validates :name, :priority, presence: true

  scope :ativas, -> { where(active: true).order(:priority) }

  def matches?(lead)
    return true if rules.blank?
    source_match = rules['source'].blank? || lead.source == rules['source']
    form_match = rules['form_name'].blank? || lead.metadata&.dig('form_name').to_s.include?(rules['form_name'])
    source_match && form_match
  end

  def next_seller
    active_sellers = queue_sellers.active.order(:id)
    return nil if active_sellers.empty?
    idx = round_robin_index % active_sellers.count
    qs = active_sellers[idx]
    update_column(:round_robin_index, round_robin_index + 1)
    qs.seller
  end
end

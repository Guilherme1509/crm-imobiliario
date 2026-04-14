class Message < ApplicationRecord
  belongs_to :lead
  belongs_to :seller, optional: true

  validates :body, :direction, presence: true

  scope :enviadas,  -> { where(direction: 'out') }
  scope :recebidas, -> { where(direction: 'in') }

  after_create :update_lead_interaction

  private

  def update_lead_interaction
    lead.update_column(:last_interaction_at, sent_at || created_at) if direction == 'out'
  end
end

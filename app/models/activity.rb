class Activity < ApplicationRecord
  belongs_to :lead
  belongs_to :seller

  validates :kind, :status, :scheduled_at, presence: true

  scope :pendente,  -> { where(status: 'pendente') }
  scope :atrasada,  -> { where(status: 'pendente').where('scheduled_at < ?', Time.current) }
  scope :hoje,      -> { where(scheduled_at: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :futuras,   -> { where('scheduled_at > ?', Time.current) }
  scope :visita_hoje, ->(seller_id) {
    where(seller_id: seller_id, kind: 'visita', status: 'pendente')
      .where(scheduled_at: Time.current.beginning_of_day..Time.current.end_of_day)
  }
  scope :pendentes_do_seller, ->(seller_id) {
    where(seller_id: seller_id, status: 'pendente')
  }
end

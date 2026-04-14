class Lead < ApplicationRecord
  include PgSearch::Model

  pg_search_scope :search_by_name_or_phone,
    against: [:name, :phone, :email],
    using: { tsearch: { prefix: true } }

  belongs_to :company
  belongs_to :seller, optional: true
  belongs_to :property, optional: true

  has_many :activities, dependent: :destroy
  has_many :messages, dependent: :destroy
  has_many :lead_tags, dependent: :destroy
  has_many :tags, through: :lead_tags
  has_many :proposals, dependent: :destroy
  has_many :lead_audits, dependent: :destroy

  STAGES = %w[novo em_atendimento visita_agendada proposta fechado arquivado bolsao].freeze
  SOURCES = %w[facebook_leads instagram_leads whatsapp importado manual].freeze

  validates :name, :phone, :company, presence: true
  validates :stage, inclusion: { in: STAGES }
  validates :source, inclusion: { in: SOURCES }, allow_blank: true

  scope :novo,            -> { where(stage: 'novo') }
  scope :em_atendimento,  -> { where(stage: 'em_atendimento') }
  scope :visita_agendada, -> { where(stage: 'visita_agendada') }
  scope :proposta,        -> { where(stage: 'proposta') }
  scope :fechado,         -> { where(stage: 'fechado') }
  scope :arquivado,       -> { where(stage: 'arquivado') }
  scope :bolsao,          -> { where(stage: 'bolsao') }
  scope :ativo,           -> { where.not(stage: %w[arquivado fechado]) }
  scope :favorito,        -> { where(is_favorite: true) }
  scope :nao_interagido,  -> { where(last_interaction_at: nil) }
  scope :recentes,        -> { order(received_at: :desc) }
  scope :com_visita_hoje, ->(seller_id) {
    joins(:activities).merge(Activity.visita_hoje(seller_id))
  }
  scope :a_fazer, ->(seller_id) {
    joins(:activities).merge(Activity.pendentes_do_seller(seller_id))
  }

  after_create :log_criacao

  private

  def log_criacao
    lead_audits.create!(action: 'criado', description: "Lead criado — origem: #{source}")
  end
end

class Property < ApplicationRecord
  belongs_to :company
  has_many :leads, dependent: :nullify

  validates :title, :kind, presence: true

  KINDS = %w[apartamento casa terreno comercial loteamento].freeze
end

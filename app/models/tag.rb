class Tag < ApplicationRecord
  belongs_to :company
  has_many :lead_tags, dependent: :destroy
  has_many :leads, through: :lead_tags

  validates :name, presence: true
end

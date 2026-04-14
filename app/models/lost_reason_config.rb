class LostReasonConfig < ApplicationRecord
  belongs_to :company

  validates :name, presence: true
end

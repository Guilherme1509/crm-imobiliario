class WhatsappConfig < ApplicationRecord
  belongs_to :company

  validates :phone_number_id, presence: true, if: :is_active?
  validates :webhook_verify_token, presence: true

  # Generates random token before validation if not present
  before_validation :generate_verify_token, on: :create

  def active?
    is_active && phone_number_id.present? && access_token.present?
  end

  private

  def generate_verify_token
    self.webhook_verify_token ||= SecureRandom.hex(16)
  end
end

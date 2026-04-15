class Company < ApplicationRecord
  has_many :sellers, dependent: :destroy
  has_many :leads, dependent: :destroy
  has_many :distribution_queues, dependent: :destroy
  has_many :properties, dependent: :destroy
  has_many :tags, dependent: :destroy
  has_many :lost_reason_configs, dependent: :destroy
  has_many :lead_source_integrations, dependent: :destroy
  has_one  :whatsapp_config,          dependent: :destroy

  validates :name, presence: true

  before_save :generate_slug

  def business_open?
    day = Time.current.strftime('%a').downcase
    hours = business_hours&.dig(day)
    return true if hours.nil?
    return false unless hours['active']
    current_time = Time.current.strftime('%H:%M')
    current_time >= hours['start'] && current_time <= hours['end']
  end

  private

  def generate_slug
    self.slug = name.parameterize if slug.blank? || name_changed?
  end
end

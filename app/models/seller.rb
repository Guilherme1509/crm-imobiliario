class Seller < ApplicationRecord
  devise :database_authenticatable, :rememberable, :recoverable

  belongs_to :company
  has_many :leads, dependent: :nullify
  has_many :activities, dependent: :nullify
  has_many :messages, dependent: :nullify
  has_many :queue_sellers, dependent: :destroy
  has_many :distribution_queues, through: :queue_sellers
  has_many :push_subscriptions, dependent: :destroy
  has_many :notifications, dependent: :destroy

  validates :name, :username, :email, presence: true
  validates :username, uniqueness: { case_sensitive: false }
  validates :email, uniqueness: { case_sensitive: false }
  validates :role, inclusion: { in: %w[admin manager seller] }

  scope :active, -> { where(active: true) }
  scope :by_company, ->(company) { where(company: company) }
end

class Notification < ApplicationRecord
  belongs_to :seller
  belongs_to :company

  scope :unread,  -> { where(read_at: nil) }
  scope :recent,  -> { order(created_at: :desc) }

  def mark_as_read!
    update!(read_at: Time.current) unless read_at
  end
end

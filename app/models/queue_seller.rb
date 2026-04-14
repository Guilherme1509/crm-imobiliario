class QueueSeller < ApplicationRecord
  belongs_to :distribution_queue
  belongs_to :seller

  scope :active, -> { where(active: true) }
end

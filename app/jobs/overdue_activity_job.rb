class OverdueActivityJob < ApplicationJob
  queue_as :default

  def perform
    Activity.where(status: "pendente")
            .where("scheduled_at < ?", Time.current)
            .update_all(status: "atrasada")
  end
end

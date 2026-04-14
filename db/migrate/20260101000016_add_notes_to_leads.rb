class AddNotesToLeads < ActiveRecord::Migration[8.1]
  def change
    add_column :leads, :notes, :text
  end
end

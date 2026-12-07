class AddDeliveryTypeToRecipient < ActiveRecord::Migration[7.0]
  def change
    add_column :recipients, :delivery_type, :integer, null: false
  end
end

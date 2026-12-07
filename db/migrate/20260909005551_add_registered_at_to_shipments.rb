class AddRegisteredAtToShipments < ActiveRecord::Migration[7.0]
  def change
    add_column :shipments, :registered_at, :datetime
  end
end

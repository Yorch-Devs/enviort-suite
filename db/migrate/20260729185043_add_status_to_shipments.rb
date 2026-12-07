class AddStatusToShipments < ActiveRecord::Migration[7.0]
  def change
    add_column :shipments, :status, :integer, default: 0
  end
end

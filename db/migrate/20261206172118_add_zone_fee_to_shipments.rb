class AddZoneFeeToShipments < ActiveRecord::Migration[7.0]
  def change
    add_column :shipments, :zone_fee, :decimal, default: 0
  end
end

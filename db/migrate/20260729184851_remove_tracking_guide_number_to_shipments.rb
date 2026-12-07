class RemoveTrackingGuideNumberToShipments < ActiveRecord::Migration[7.0]
  def change
    remove_column :shipments, :tracking_number, if_exists: true
    remove_index :shipments, :tracking_number, if_exists: true
  end
end

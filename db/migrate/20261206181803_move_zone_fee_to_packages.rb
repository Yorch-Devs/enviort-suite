class MoveZoneFeeToPackages < ActiveRecord::Migration[7.0]
  def change
    remove_column :shipments, :zone_fee, :decimal, if_exists: true
    add_column :packages, :zone_fee, :decimal, default: 0
  end
end

class AddNextTripToShipments < ActiveRecord::Migration[7.0]
  def change
    add_column :shipments, :next_trip_date, :date
  end
end

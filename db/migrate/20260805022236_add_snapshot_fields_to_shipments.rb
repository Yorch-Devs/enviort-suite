class AddSnapshotFieldsToShipments < ActiveRecord::Migration[7.0]
  def change
    add_column :shipments, :customer_name, :string
    add_column :shipments, :customer_phone, :string
    add_column :shipments, :customer_phone_code, :string

    add_column :shipments, :recipient_name, :string
    add_column :shipments, :recipient_phone, :string
    add_column :shipments, :recipient_city, :string
    add_column :shipments, :recipient_state, :string
    add_column :shipments, :recipient_zip_code, :string
    add_column :shipments, :recipient_delivery_type, :integer
    add_column :shipments, :recipient_home_address, :string
    add_column :shipments, :recipient_pickup_location, :string
  end
end

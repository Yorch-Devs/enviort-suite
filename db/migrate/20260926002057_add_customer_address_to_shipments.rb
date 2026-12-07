class AddCustomerAddressToShipments < ActiveRecord::Migration[7.0]
  def change
    add_column :shipments, :customer_address, :string
  end
end

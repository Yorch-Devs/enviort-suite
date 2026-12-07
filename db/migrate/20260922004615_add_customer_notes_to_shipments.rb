class AddCustomerNotesToShipments < ActiveRecord::Migration[7.0]
  def change
    add_column :shipments, :customer_notes, :string
  end
end

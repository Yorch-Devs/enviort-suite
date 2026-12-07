class AddAddressToRecipients < ActiveRecord::Migration[7.0]
  def change
    add_column :recipients, :home_address, :string
    remove_column :recipients, :street, if_exists: true
    remove_column :recipients, :ext_number, if_exists: true
    remove_column :recipients, :int_number, if_exists: true
  end
end

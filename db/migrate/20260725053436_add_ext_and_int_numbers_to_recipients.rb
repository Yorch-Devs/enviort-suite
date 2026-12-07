class AddExtAndIntNumbersToRecipients < ActiveRecord::Migration[7.0]
  def change
    add_column :recipients, :ext_number, :string
    add_column :recipients, :int_number, :string
  end
end

class AddStreetToRecipients < ActiveRecord::Migration[7.0]
  def change
    add_column :recipients, :street, :string
  end
end

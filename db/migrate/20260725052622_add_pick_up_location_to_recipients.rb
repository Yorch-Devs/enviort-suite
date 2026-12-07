class AddPickUpLocationToRecipients < ActiveRecord::Migration[7.0]
  def change
    add_column :recipients, :pickup_location, :string
  end
end

class AddTrackingNumberToPackages < ActiveRecord::Migration[7.0]
  def change
    add_column :packages, :tracking_number, :string
  end
end

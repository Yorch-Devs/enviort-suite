class AddCarrierToPackages < ActiveRecord::Migration[7.0]
  def change
    add_column :packages, :carrier, :string
  end
end

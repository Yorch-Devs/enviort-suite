class AddNotesToPackages < ActiveRecord::Migration[7.0]
  def change
    add_column :packages, :notes, :string
  end
end

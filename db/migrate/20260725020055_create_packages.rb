class CreatePackages < ActiveRecord::Migration[7.0]
  def change
    create_table :packages, id: :uuid do |t|
      t.references :shipment, null: false, foreign_key: true, type: :uuid
      t.string :name, null: false
      t.decimal :price, null: false

      t.timestamps
    end
  end
end

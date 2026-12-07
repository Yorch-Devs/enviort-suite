class CreateShipments < ActiveRecord::Migration[7.0]
  def change
    create_table :shipments, id: :uuid do |t|
      t.references :trip, null: false, foreign_key: true, type: :uuid
      t.references :recipient, foreign_key: true, type: :uuid
      t.references :customer, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :tracking_number
      t.integer :shipment_number

      t.timestamps
    end

    add_index :shipments, :shipment_number
    add_index :shipments, :tracking_number
  end
end

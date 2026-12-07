class CreatePayments < ActiveRecord::Migration[7.0]
  def change
    create_table :payments, id: :uuid do |t|
      t.references :shipment, null: false, foreign_key: true, type: :uuid
      t.decimal :amount, null: false
      t.integer :payment_method, null: false

      t.timestamps
    end

    add_index :payments, :payment_method
  end
end

class CreateProducts < ActiveRecord::Migration[7.0]
  def change
    create_table :products, id: :uuid do |t|
      t.string :name, null: false
      t.decimal :price, null: false
      t.timestamps
    end

    add_index :products, :name
  end
end

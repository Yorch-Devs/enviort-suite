class CreateRecipients < ActiveRecord::Migration[7.0]
  def change
    create_table :recipients, id: :uuid do |t|
      t.string :name, null: false
      t.string :phone
      t.string :city, null: false
      t.string :state, null: false
      t.string :zip_code

      t.timestamps
    end

    add_index :recipients, :name
    add_index :recipients, :phone
  end
end

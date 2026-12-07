class CreateExpenses < ActiveRecord::Migration[7.0]
  def change
    create_table :expenses, id: :uuid do |t|
      t.references :trip, null: false, foreign_key: true, type: :uuid
      t.string :title, null: false
      t.decimal :amount, null: false

      t.timestamps
    end
  end
end

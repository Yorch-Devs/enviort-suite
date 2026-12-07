class CreateTrips < ActiveRecord::Migration[7.0]
  def change
    create_table :trips, id: :uuid do |t|
      t.date :date, null: false

      t.timestamps
    end

    add_index :trips, :date
  end
end

class CreatePlatformSettings < ActiveRecord::Migration[7.0]
  def change
    create_table :platform_settings, id: :uuid do |t|
      t.date :next_trip_date

      t.timestamps
    end
  end
end

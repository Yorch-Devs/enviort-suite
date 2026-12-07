class CreateUserPermissions < ActiveRecord::Migration[7.0]
  def change
    create_table :user_permissions, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :permission, null: false

      t.timestamps
    end

    add_index :user_permissions, %i[user_id permission]
  end
end

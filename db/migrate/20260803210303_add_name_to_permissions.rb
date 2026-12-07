class AddNameToPermissions < ActiveRecord::Migration[7.0]
  def change
    rename_column :user_permissions, :permission, :name
  end
end

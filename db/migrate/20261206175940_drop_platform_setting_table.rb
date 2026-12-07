class DropPlatformSettingTable < ActiveRecord::Migration[7.0]
  def change
    drop_table :platform_settings, if_exists: true
  end
end

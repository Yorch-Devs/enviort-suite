class AddIndexToRecipients < ActiveRecord::Migration[7.0]
  def change
    add_index :recipients, :zip_code
  end
end

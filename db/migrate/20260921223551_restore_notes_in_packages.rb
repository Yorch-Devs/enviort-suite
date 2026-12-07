class RestoreNotesInPackages < ActiveRecord::Migration[7.0]
  def change
    add_column :packages, :public_notes, :string
  end
end

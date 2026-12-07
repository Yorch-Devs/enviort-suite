class RemoveInternalNotesFromPackages < ActiveRecord::Migration[7.0]
  def change
    remove_column :packages, :internal_notes, if_exists: true
  end
end

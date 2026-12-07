class RenameNotesInPackages < ActiveRecord::Migration[7.0]
  def change
    rename_column :packages, :notes, :internal_notes
  end
end

class AddDeclarationToPackages < ActiveRecord::Migration[7.0]
  def change
    add_column :packages, :declaration, :string
  end
end

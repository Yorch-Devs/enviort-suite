class CreateTenantSystems < ActiveRecord::Migration[7.0]
  def change
    create_table :tenant_systems, id: :uuid do |t|
      t.integer :status, default: 0

      t.timestamps
    end
  end
end

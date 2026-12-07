class AddZoneFeeToTenantSystem < ActiveRecord::Migration[7.0]
  def change
    add_column :tenant_systems, :zone_fee, :decimal, default: 0
  end
end

class AddOverweightColumnsToTenantSystem < ActiveRecord::Migration[7.0]
  def change
    add_column :tenant_systems, :overweight_limit_lb, :decimal
    add_column :tenant_systems, :overweight_fee_per_lb, :decimal
  end
end

class AdInsuranceInfoToPackages < ActiveRecord::Migration[7.0]
  def change
    add_reference :packages, :package_insurance_plan, foreign_key: true, null: true, type: :uuid
    add_column :packages, :insurance_cost, :decimal, default: 0
    add_column :packages, :insurance_coverage, :decimal, default: 0
  end
end

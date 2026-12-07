class CreatePackageInsurancePlans < ActiveRecord::Migration[7.0]
  def change
    create_table :package_insurance_plans, id: :uuid do |t|
      t.decimal :cost
      t.decimal :coverage

      t.timestamps
    end
  end
end

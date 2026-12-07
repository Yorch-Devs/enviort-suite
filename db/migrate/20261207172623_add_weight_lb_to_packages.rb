class AddWeightLbToPackages < ActiveRecord::Migration[7.0]
  def change
    add_column :packages, :weight_lb, :decimal
    add_column :packages, :overweight_fee, :decimal, default: 0
  end
end

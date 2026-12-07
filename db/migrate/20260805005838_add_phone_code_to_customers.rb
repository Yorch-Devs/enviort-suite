class AddPhoneCodeToCustomers < ActiveRecord::Migration[7.0]
  def change
    add_column :customers, :phone_code, :string
  end
end

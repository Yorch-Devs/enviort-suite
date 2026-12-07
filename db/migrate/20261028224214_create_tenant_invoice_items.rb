class CreateTenantInvoiceItems < ActiveRecord::Migration[7.0]
  def change
    create_table :tenant_invoice_items, id: :uuid do |t|
      t.string :description
      t.integer :amount_cents
      t.references :tenant_invoice, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end
  end
end

class CreateTenantInvoices < ActiveRecord::Migration[7.0]
  def change
    create_table :tenant_invoices, id: :uuid do |t|
      t.string :invoice_suite_id, null: false
      t.integer :status
      t.date :due_date
      t.integer :total_cents
      t.string :stripe_invoice_id
      t.string :hosted_invoice_url
      t.string :invoice_pdf
      t.datetime :paid_at
      t.datetime :voided_at
      t.string :description
      t.string :invoice_number

      t.timestamps
    end

    add_index :tenant_invoices, :invoice_suite_id
    add_index :tenant_invoices, :status
    add_index :tenant_invoices, :stripe_invoice_id
    add_index :tenant_invoices, :invoice_number
  end
end

#
# rails g model TenantInvoice invoice_suite_id status:integer due_date:date total_cents:integer stripe_invoice_id hosted_invoice_url invoice_pdf paid_at:datetime voided_at:datetime description invoice_number:string

class TenantInvoiceItem < ApplicationRecord
  belongs_to :tenant_invoice

  def amount
    amount_cents.nil? ? nil : amount_cents / 100.0
  end
end

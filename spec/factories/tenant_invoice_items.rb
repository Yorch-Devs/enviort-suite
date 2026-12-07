FactoryBot.define do
  factory :tenant_invoice_item do
    description { 'Suscripción mensual' }
    amount_cents { 5000 }
    tenant_invoice { create(:tenant_invoice) }
  end
end

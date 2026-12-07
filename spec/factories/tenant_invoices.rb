FactoryBot.define do
  factory :tenant_invoice do
    sequence(:invoice_suite_id) { |n| "inv_suite_#{n}" }
    status { TENANT_INVOICE_OPEN_STATUS }
    due_date { Date.current + 15.days }
    total_cents { 10_000 }
    sequence(:stripe_invoice_id) { |n| "in_stripe_#{n}" }
    hosted_invoice_url { 'https://invoice.stripe.com/i/test' }
    invoice_pdf { 'https://invoice.stripe.com/i/test/pdf' }
    paid_at { nil }
    voided_at { nil }
    description { 'Suscripción mensual' }
    sequence(:invoice_number) { |n| "INV-#{n.to_s.rjust(4, '0')}" }
  end
end

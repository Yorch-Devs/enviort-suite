FactoryBot.define do
  factory :payment do
    shipment { create(:shipment) }
    amount { '100' }
    payment_method { CASH_PAYMENT_METHOD }
  end
end

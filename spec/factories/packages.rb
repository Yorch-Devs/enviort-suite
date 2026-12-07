FactoryBot.define do
  factory :package do
    shipment { create(:shipment) }
    product { create(:product) }
    name { product.name }
    price { product.price }
    status { IN_PREPARATION_STATUS }
    tracking_number { nil }
    carrier { nil }
    declaration { nil }
    public_notes { nil }
  end
end

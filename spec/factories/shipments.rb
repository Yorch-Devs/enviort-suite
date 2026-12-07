FactoryBot.define do
  factory :shipment do
    user { create(:user) }
    trip { create(:trip) }
    customer { create(:customer) }
    recipient { create(:recipient) }
    shipment_number { nil }
    status { SHIPMENT_DRAFT_STATUS }
    customer_name { customer.name }
    customer_phone { customer.phone }
    customer_phone_code { customer.phone_code }
    customer_notes { customer.notes }
    customer_address { customer.address }
    recipient_name { recipient.name }
    recipient_phone { recipient.phone }
    recipient_city { recipient.city }
    recipient_state { recipient.state }
    recipient_zip_code { recipient.zip_code }
    recipient_delivery_type { recipient.delivery_type }
    recipient_home_address { recipient.home_address }
    recipient_pickup_location { recipient.pickup_location }
    registered_at { nil }
  end
end

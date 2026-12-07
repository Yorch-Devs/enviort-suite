FactoryBot.define do
  factory :recipient do
    name { 'Jane Smith' }
    phone { '1234567890' }
    city { 'SAN_LUIS_POTOSÍ' }
    state { 'SAN_LUIS_POTOSÍ' }
    delivery_type { RECIPIENTS_DELIVERY_TYPE_AS_HOME }
    zip_code { '12312' }
    home_address { 'Street 133 My dummy home address' }

    trait :deliver_as_pickup do
      delivery_type { RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP }
      pickup_location { 'Other addrees for pickup location' }
    end
  end
end

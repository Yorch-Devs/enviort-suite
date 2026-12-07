FactoryBot.define do
  factory :customer do
    name { 'John Smith' }
    phone_code { '521' }
    sequence(:phone) { |n| n.to_s.rjust(10, '0') }
    notes { 'Dummy notes' }
    address { 'My dummy address' }
  end
end

FactoryBot.define do
  factory :expense do
    trip { create(:trip) }
    title { 'Fuel' }
    amount { 500.0 }
  end
end

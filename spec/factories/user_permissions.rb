FactoryBot.define do
  factory :user_permission do
    user { create(:user) }
    name { TRIPS_READ }
  end
end

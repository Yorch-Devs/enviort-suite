FactoryBot.define do
  factory :trip do
    sequence(:date) { |n| Date.today + n.days }
  end
end

FactoryBot.define do
  factory :user do
    name { 'Test User' }
    sequence(:email) { |n| "test#{n}@gmail.com" }
    password { '12121212' }
    password_confirmation { '12121212' }
    role { USER_OWNER_ROLE }

    trait :as_employee do
      role { USER_EMPLOYEE_ROLE }
    end

    trait :as_system do
      role { USER_SYSTEM_ROLE }
    end

    after(:create) do |user|
      ALL_PERMISSIONS.each do |permission_name|
        create(:user_permission, user:, name: permission_name)
      end
    end
  end
end

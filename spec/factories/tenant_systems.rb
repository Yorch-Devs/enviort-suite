FactoryBot.define do
  factory :tenant_system do
    status { TENANT_STATUS_ACTIVE }
    zone_fee { 15 }
    overweight_limit_lb { 88 }
    overweight_fee_per_lb { 1 }
  end
end

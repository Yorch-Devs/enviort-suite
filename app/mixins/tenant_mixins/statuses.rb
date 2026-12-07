module TenantMixins
  module Statuses
    TENANT_STATUS_ACTIVE          = 'active'.freeze
    TENANT_PAYMENT_PENDING_STATUS = 'payment_pending'.freeze
    TENANT_SUSPENDED_STATUS       = 'suspended'.freeze

    ALL_TENANT_STATUSES = [
      TENANT_STATUS_ACTIVE,
      TENANT_PAYMENT_PENDING_STATUS,
      TENANT_SUSPENDED_STATUS
    ].freeze
  end
end

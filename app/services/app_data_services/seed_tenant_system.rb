module AppDataServices
  class SeedTenantSystem
    class << self
      include TenantMixins::Statuses

      TENANT_ZONE_FEE = 15

      def call
        return if TenantSystem.count.positive?

        puts 'Seeding tenant system...'
        TenantSystem.create!(status: TENANT_STATUS_ACTIVE, zone_fee: TENANT_ZONE_FEE)
        puts 'Finished seeding tenant system.'
      end
    end
  end
end

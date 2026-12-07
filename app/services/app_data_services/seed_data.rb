module AppDataServices
  class SeedData
    class << self
      include UserPermissionsMixins::PermissionsMixin

      def call
        return if Rails.env.test?

        AppDataServices::SeedUsers.call
        AppDataServices::SeedUserPermissions.call
        AppDataServices::SeedTenantSystem.call
        AppDataServices::SeedPackageInsurancePlans.call
      end
    end
  end
end

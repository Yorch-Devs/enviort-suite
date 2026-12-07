module AppDataServices
  class SeedUserPermissions
    class << self
      include UserPermissionsMixins::PermissionsMixin

      def call
        return if User.count.zero?

        puts 'Seeding user permissions...'
        emails = []

        users_data = Rails.application.credentials.dig(:app, :users, :system)
        emails += users_data.map { |user| user[:email] }

        users_data = Rails.application.credentials.dig(:app, :users, :owners)
        emails += users_data.map { |user| user[:email] }

        emails.each { |email| seed_user_permissions(email) }
        puts 'Finished seeding user permissions.'
      end

      private

      def seed_user_permissions(email)
        user = User.find_by(email:)
        return if user.blank?

        user.user_permissions.destroy_all

        ALL_PERMISSIONS.each do |permission_name|
          user.user_permissions.create(name: permission_name)
        end
      end
    end
  end
end

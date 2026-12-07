module AppDataServices
  class SeedUsers
    class << self
      include UsersMixins::RolesMixin

      def call
        return if User.count.positive?

        puts 'Seeding users...'
        seed_system_users
        seed_owner_users
        puts 'Finished seeding users.'
      end

      def seed_system_users
        users_data = Rails.application.credentials.dig(:app, :users, :system)
        create_users(users_data, USER_SYSTEM_ROLE)
      end

      def seed_owner_users
        users_data = Rails.application.credentials.dig(:app, :users, :owners)
        create_users(users_data, USER_OWNER_ROLE)
      end

      def create_users(users_data, role)
        users_data.each_with_index do |user, index|
          next if User.find_by(email: user[:email])

          password  = '121212'
          User.create(name: user[:name], email: user[:email], role:, password:, password_confirmation: password)
        end
      end
    end
  end
end

module AdminForms
  module Users
    class CreateUser < BaseForm
      include UserPermissionsMixins::PermissionsMixin
      include UsersMixins::RolesMixin

      DEFAULT_ROLE = 'employee'.freeze

      attribute :name,  :string
      attribute :email, :string
      attribute :user
      attribute :products_permissions,          :boolean, default: false
      attribute :customers_permissions,         :boolean, default: false
      attribute :recipients_permissions,        :boolean, default: false
      attribute :shipments_permissions,         :boolean, default: false
      attribute :trips_permissions,             :boolean, default: false
      attribute :expenses_permissions,          :boolean, default: false
      attribute :shipping_labels_permissions,   :boolean, default: false
      attribute :packages_statuses_permissions, :boolean, default: false
      attribute :reports_permissions,           :boolean, default: false

      validates :name, :email, presence: true
      validate :email_uniqueness, if: -> { email.present? }

      def save
        valid? ? perform : false
      end

      private

      def perform
        ActiveRecord::Base.transaction do
          password = SecureRandom.alphanumeric(16)
          user = User.create(name:, email:, password:, password_confirmation: password, role: USER_EMPLOYEE_ROLE)
          user.user_permissions.create(name: PRODUCTS_READ) if products_permissions
          user.user_permissions.create(name: CUSTOMERS_READ) if customers_permissions
          user.user_permissions.create(name: RECIPIENTS_READ) if recipients_permissions
          user.user_permissions.create(name: SHIPMENTS_READ) if shipments_permissions
          user.user_permissions.create(name: TRIPS_READ) if trips_permissions
          user.user_permissions.create(name: EXPENSES_READ) if expenses_permissions
          user.user_permissions.create(name: SHIPPING_LABELS_READ) if shipping_labels_permissions
          user.user_permissions.create(name: PACKAGES_STATUSES_READ) if packages_statuses_permissions
          user.user_permissions.create(name: REPORTS_READ) if reports_permissions
          self.user = user
        end
      end

      def email_uniqueness
        errors.add(:email, :email_exists) if User.exists?(email:)
      end
    end
  end
end

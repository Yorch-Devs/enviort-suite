module AdminForms
  module Users
    class UpdateUser < BaseForm
      include UserPermissionsMixins::PermissionsMixin

      attribute :user
      attribute :name,                          :string
      attribute :products_permissions,          :boolean
      attribute :customers_permissions,         :boolean
      attribute :recipients_permissions,        :boolean
      attribute :shipments_permissions,         :boolean
      attribute :trips_permissions,             :boolean
      attribute :expenses_permissions,          :boolean
      attribute :shipping_labels_permissions,   :boolean
      attribute :packages_statuses_permissions, :boolean
      attribute :reports_permissions,           :boolean

      validates :name, :user, presence: true

      def save
        valid? ? perform : false
      end

      private

      def perform
        ActiveRecord::Base.transaction do
          user.name = name if name.present?
          user.save
          user.user_permissions.destroy_all
          user.user_permissions.create(name: PRODUCTS_READ) if products_permissions
          user.user_permissions.create(name: CUSTOMERS_READ) if customers_permissions
          user.user_permissions.create(name: RECIPIENTS_READ) if recipients_permissions
          user.user_permissions.create(name: SHIPMENTS_READ) if shipments_permissions
          user.user_permissions.create(name: TRIPS_READ) if trips_permissions
          user.user_permissions.create(name: EXPENSES_READ) if expenses_permissions
          user.user_permissions.create(name: SHIPPING_LABELS_READ) if shipping_labels_permissions
          user.user_permissions.create(name: PACKAGES_STATUSES_READ) if packages_statuses_permissions
          user.user_permissions.create(name: REPORTS_READ) if reports_permissions
        end

        true
      end
    end
  end
end

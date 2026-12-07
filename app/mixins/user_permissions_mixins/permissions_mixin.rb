module UserPermissionsMixins
  module PermissionsMixin
    PRODUCTS_READ           = 'products.read'.freeze
    CUSTOMERS_READ          = 'customers.read'.freeze
    RECIPIENTS_READ         = 'recipients.read'.freeze
    SHIPMENTS_READ          = 'shipments.read'.freeze
    TRIPS_READ              = 'trips.read'.freeze
    EXPENSES_READ           = 'expenses.read'.freeze
    SHIPPING_LABELS_READ    = 'shipping_labels.read'.freeze
    PACKAGES_STATUSES_READ  = 'packages_statuses.read'.freeze
    REPORTS_READ            = 'reports.read'.freeze

    OPERATIONS_PERMISSIONS  = [TRIPS_READ, SHIPMENTS_READ, SHIPPING_LABELS_READ, PACKAGES_STATUSES_READ].freeze
    CATALOG_PERMISSIONS     = [PRODUCTS_READ, CUSTOMERS_READ, RECIPIENTS_READ].freeze
    FINANCE_PERMISSIONS     = [EXPENSES_READ, REPORTS_READ].freeze

    ALL_PERMISSIONS = [
      PRODUCTS_READ,
      CUSTOMERS_READ,
      RECIPIENTS_READ,
      SHIPMENTS_READ,
      TRIPS_READ,
      EXPENSES_READ,
      SHIPPING_LABELS_READ,
      PACKAGES_STATUSES_READ,
      REPORTS_READ
    ].freeze
  end
end

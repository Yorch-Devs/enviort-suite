module UserPermissionsHelper
  include UserPermissionsMixins::PermissionsMixin

  def user_permission_readable(user_permission)
    case user_permission.name
    when CUSTOMERS_READ then 'Clientes'
    when EXPENSES_READ then 'Gastos'
    when PRODUCTS_READ then 'Productos'
    when RECIPIENTS_READ then 'Destinos'
    when SHIPMENTS_READ then 'Envios'
    when TRIPS_READ then 'Viajes'
    when SHIPPING_LABELS_READ then 'Guias de rastreo'
    when PACKAGES_STATUSES_READ then 'Estatus de paquetes'
    when REPORTS_READ then 'Reportes'
    end
  end

  def show_catalog_menu?
    tenant_system.accessible? && (
      current_user.can?(CUSTOMERS_READ) ||
        current_user.can?(PRODUCTS_READ) ||
        current_user.can?(RECIPIENTS_READ)
    )
  end

  def show_finance_menu?
    tenant_system.accessible? && (
      current_user.can?(EXPENSES_READ) ||
        current_user.can?(REPORTS_READ)
    )
  end

  def show_customers_link?
    current_user.can?(CUSTOMERS_READ) && tenant_system.accessible?
  end

  def show_expenses_link?
    current_user.can?(EXPENSES_READ) && tenant_system.accessible?
  end

  def show_products_link?
    current_user.can?(PRODUCTS_READ) && tenant_system.accessible?
  end

  def show_recipients_link?
    current_user.can?(RECIPIENTS_READ) && tenant_system.accessible?
  end

  def show_shipments_link?
    current_user.can?(SHIPMENTS_READ) && tenant_system.accessible?
  end

  def show_trips_link?
    current_user.can?(TRIPS_READ) && tenant_system.accessible?
  end

  def show_shipping_labels_link?
    current_user.can?(SHIPPING_LABELS_READ) && tenant_system.accessible?
  end

  def show_packages_statuses_link?
    current_user.can?(PACKAGES_STATUSES_READ) && tenant_system.accessible?
  end

  def show_reports_link?
    current_user.can?(REPORTS_READ) && tenant_system.accessible?
  end

  def permission_customers_read
    CUSTOMERS_READ
  end

  def permission_expenses_read
    EXPENSES_READ
  end

  def permission_products_read
    PRODUCTS_READ
  end

  def permission_recipients_read
    RECIPIENTS_READ
  end

  def permission_shipments_read
    SHIPMENTS_READ
  end

  def permission_trips_read
    TRIPS_READ
  end

  def permission_shipping_labels_read
    SHIPPING_LABELS_READ
  end

  def permission_packages_statuses_read
    PACKAGES_STATUSES_READ
  end

  def permission_reports_read
    REPORTS_READ
  end

  def total_permissions_available
    ALL_PERMISSIONS.size
  end
end

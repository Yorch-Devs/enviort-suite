module TenantSystemsHelper
  include TenantMixins::Statuses

  def tenant_system_status_options
    ALL_TENANT_STATUSES.map { |status| [TenantSystem.new(status:).status_formatted, status] }
  end

  def tenant_system_status_classes(status)
    case status
    when TENANT_STATUS_ACTIVE then 'bg-emerald-50 text-emerald-700 ring-emerald-600/20'
    when TENANT_PAYMENT_PENDING_STATUS then 'bg-yellow-50 text-yellow-800 ring-yellow-600/20'
    when TENANT_SUSPENDED_STATUS then 'bg-red-50 text-red-700 ring-red-600/20'
    end
  end
end

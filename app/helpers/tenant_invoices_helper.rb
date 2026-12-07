module TenantInvoicesHelper
  include TenantMixins::InvoiceStatuses

  def tenant_invoice_status_classes(status)
    case status
    when TENANT_INVOICE_DRAFT_STATUS then 'bg-gray-100 text-gray-700'
    when TENANT_INVOICE_STRIPE_DRAFT_STATUS then 'bg-yellow-100 text-yellow-700'
    when TENANT_INVOICE_OPEN_STATUS then 'bg-cyan-100 text-cyan-800'
    when TENANT_INVOICE_PAID_STATUS then 'bg-green-100 text-green-700'
    when TENANT_INVOICE_VOID_STATUS then 'bg-red-100 text-red-500'
    when TENANT_INVOICE_UNCOLLECTIBLE_STATUS then 'bg-orange-100 text-orange-700'
    end
  end
end

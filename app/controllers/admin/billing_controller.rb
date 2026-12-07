module Admin
  class BillingController < BaseAdminController
    skip_before_action :tenant_active?
    before_action :tenant_system

    def index
      @tenant_invoices = TenantInvoice.visible.order(created_at: :desc)
    end

    def tenant_invoice
      @tenant_invoice       = TenantInvoice.visible.find(params[:id])
      @tenant_invoice_items = @tenant_invoice.tenant_invoice_items.order(:description)
    end
  end
end

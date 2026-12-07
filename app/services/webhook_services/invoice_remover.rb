module WebhookServices
  class InvoiceRemover
    def initialize(payload)
      @invoice = payload[:invoice]
    end

    def call
      Rails.logger.info "✅ InvoiceRemover initialized."

      if tenant_invoice
        Rails.logger.info "✅ InvoiceRemover found tenant invoice."
        tenant_invoice.destroy
      else
        Rails.logger.info "⚠️ InvoiceRemover did not find tenant invoice."
      end

      Rails.logger.info "✅ InvoiceRemover finished."
    end

    private

    def tenant_invoice
      @tenant_invoice ||= TenantInvoice.find_by(invoice_suite_id: @invoice[:id])
    end
  end
end

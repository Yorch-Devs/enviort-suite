module WebhookServices
  class InvoiceSyncer
    def initialize(payload)
      @invoice        = payload[:invoice]
      @invoice_items  = payload[:invoice][:invoice_items]
    end

    def call
      Rails.logger.info "✅ InvoiceSyncer initialized."
      ActiveRecord::Base.transaction do
        tenant_invoice                    = TenantInvoice.find_or_initialize_by(invoice_suite_id: @invoice[:id])
        tenant_invoice.status             = @invoice[:status]
        tenant_invoice.due_date           = @invoice[:due_date]
        tenant_invoice.total_cents        = @invoice[:total_cents]
        tenant_invoice.stripe_invoice_id  = @invoice[:stripe_invoice_id]
        tenant_invoice.hosted_invoice_url = @invoice[:hosted_invoice_url]
        tenant_invoice.invoice_pdf        = @invoice[:invoice_pdf]
        tenant_invoice.paid_at            = @invoice[:paid_at]
        tenant_invoice.voided_at          = @invoice[:voided_at]
        tenant_invoice.description        = @invoice[:description]
        tenant_invoice.invoice_number     = @invoice[:invoice_number]
        tenant_invoice.save!
        create_invoice_items(tenant_invoice)
      end
      Rails.logger.info "✅ InvoiceSyncer finished."
    end

    private

    def create_invoice_items(tenant_invoice)
      tenant_invoice.tenant_invoice_items.destroy_all if tenant_invoice.tenant_invoice_items.present?
      return if @invoice_items.blank?

      @invoice_items.each do |item|
        tenant_invoice.tenant_invoice_items.create!(
          description: item[:description],
          amount_cents: item[:amount_cents],
        )
      end
    end
  end
end

module WebhookServices
  class EventHandler
    include TenantMixins::WebhookEvents

    def initialize(data = {})
      @event    = data[:event]
      @payload  = data[:payload]
    end

    def call
      Rails.logger.info "✅ EventHandler event: #{@event}"

      case @event
      when TENANT_EVENT_INVOICE_SYNCED then WebhookServices::InvoiceSyncer.new(@payload).call
      when TENANT_EVENT_INVOICE_DELETED then WebhookServices::InvoiceRemover.new(@payload).call
      when TENANT_EVENT_TENANT_SYNCED then WebhookServices::TenantUpdater.new(@payload).call
      else
        Rails.logger.warn "⚠️ EventHandler received unknown event: #{@event}"
      end

      Rails.logger.info "✅ EventHandler finished handling event: #{@event}"
    end
  end
end

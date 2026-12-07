module WebhookServices
  class TenantUpdater
    include TenantMixins::Statuses

    def initialize(payload)
      @tenant = payload&.dig(:tenant) || {}
      @status = @tenant[:status]
    end

    def call
      Rails.logger.info "✅ TenantUpdater initialized."
      if status_valid?
        tenant_system.status = @status
        tenant_system.save!
      else
        Rails.logger.error "❌ Invalid tenant status: #{@status}"
      end
      Rails.logger.info "✅ TenantUpdater finished."
    end

    private

    def status_valid?
      ALL_TENANT_STATUSES.include?(@status)
    end

    def tenant_system
      @tenant_system ||= TenantSystem.first_or_create!
    end
  end
end

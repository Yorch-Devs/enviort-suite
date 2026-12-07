require 'rails_helper'

RSpec.describe TenantMixins::WebhookEvents do
  describe 'constants' do
    it 'defines TENANT_EVENT_INVOICE_SYNCED' do
      expect(described_class::TENANT_EVENT_INVOICE_SYNCED).to eq('invoice.synced')
    end

    it 'defines TENANT_EVENT_INVOICE_DELETED' do
      expect(described_class::TENANT_EVENT_INVOICE_DELETED).to eq('invoice.deleted')
    end

    it 'defines TENANT_EVENT_TENANT_SYNCED' do
      expect(described_class::TENANT_EVENT_TENANT_SYNCED).to eq('tenant.synced')
    end
  end
end

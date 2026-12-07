require 'rails_helper'

RSpec.describe WebhookServices::EventHandler do
  let(:payload) { { invoice: { id: 'inv_123' } } }
  let(:service) { instance_double('Service', call: true) }

  before do
    allow(Rails.logger).to receive(:info)
    allow(Rails.logger).to receive(:warn)
  end

  describe '#call' do
    context 'when the event is invoice.synced' do
      it 'calls InvoiceSyncer with the payload' do
        expect(WebhookServices::InvoiceSyncer).to receive(:new).with(payload).and_return(service)
        expect(service).to receive(:call)

        described_class.new(event: 'invoice.synced', payload:).call
      end
    end

    context 'when the event is invoice.deleted' do
      it 'calls InvoiceRemover with the payload' do
        expect(WebhookServices::InvoiceRemover).to receive(:new).with(payload).and_return(service)
        expect(service).to receive(:call)

        described_class.new(event: 'invoice.deleted', payload:).call
      end
    end

    context 'when the event is tenant.synced' do
      let(:payload) { { tenant: { status: 'active' } } }

      it 'calls TenantUpdater with the payload' do
        expect(WebhookServices::TenantUpdater).to receive(:new).with(payload).and_return(service)
        expect(service).to receive(:call)

        described_class.new(event: 'tenant.synced', payload:).call
      end
    end

    context 'when the event is unknown' do
      it 'logs a warning and does not call any service' do
        expect(WebhookServices::InvoiceSyncer).not_to receive(:new)
        expect(WebhookServices::InvoiceRemover).not_to receive(:new)
        expect(WebhookServices::TenantUpdater).not_to receive(:new)
        expect(Rails.logger).to receive(:warn).with(/unknown event: other\.event/)

        described_class.new(event: 'other.event', payload:).call
      end
    end

    context 'when no data is given' do
      it 'logs a warning for the unknown event' do
        expect(Rails.logger).to receive(:warn).with(/unknown event/)

        described_class.new.call
      end
    end

    it 'logs the start and the end of the handling' do
      allow(WebhookServices::InvoiceSyncer).to receive(:new).and_return(service)

      expect(Rails.logger).to receive(:info).with(/EventHandler event: invoice\.synced/)
      expect(Rails.logger).to receive(:info).with(/EventHandler finished handling event: invoice\.synced/)

      described_class.new(event: 'invoice.synced', payload:).call
    end
  end
end

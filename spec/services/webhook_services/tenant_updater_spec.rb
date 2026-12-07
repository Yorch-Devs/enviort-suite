require 'rails_helper'

RSpec.describe WebhookServices::TenantUpdater do
  let!(:tenant_system) { TenantSystem.create!(status: TenantMixins::Statuses::TENANT_STATUS_ACTIVE) }

  before do
    allow(Rails.logger).to receive(:info)
    allow(Rails.logger).to receive(:error)
  end

  describe '#call' do
    it 'updates the status' do
      described_class.new({ tenant: { status: 'suspended' } }).call

      expect(tenant_system.reload).to be_suspended
    end

    it 'works with the params coming from the webhook controller' do
      payload = ActionController::Parameters.new(tenant: { status: 'active' }).permit!

      described_class.new(payload).call

      expect(tenant_system.reload).to be_active
    end

    it 'is idempotent when the same status arrives twice' do
      2.times { described_class.new({ tenant: { status: 'suspended' } }).call }

      expect(tenant_system.reload).to be_suspended
      expect(TenantSystem.count).to eq(1)
    end

    it 'creates the tenant system when it does not exist' do
      TenantSystem.delete_all

      described_class.new({ tenant: { status: 'payment_pending' } }).call

      expect(TenantSystem.first).to be_payment_pending
    end

    context 'when the status is invalid' do
      it 'does not update a status outside the enum and logs an error' do
        expect(Rails.logger).to receive(:error).with(/Invalid tenant status: canceled/)

        described_class.new({ tenant: { status: 'canceled' } }).call

        expect(tenant_system.reload).to be_active
      end

      it 'does not update a nil status' do
        described_class.new({ tenant: { status: nil } }).call

        expect(tenant_system.reload).to be_active
      end

      it 'does not fail when the tenant key is missing' do
        expect { described_class.new({}).call }.not_to raise_error

        expect(tenant_system.reload).to be_active
      end

      it 'does not fail when the payload is nil' do
        expect { described_class.new(nil).call }.not_to raise_error

        expect(tenant_system.reload).to be_active
      end
    end
  end
end

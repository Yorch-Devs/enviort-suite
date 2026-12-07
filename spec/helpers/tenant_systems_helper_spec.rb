require 'rails_helper'

RSpec.describe TenantSystemsHelper, type: :helper do
  describe '#tenant_system_status_options' do
    it 'returns every status with its label, in order' do
      expect(helper.tenant_system_status_options).to eq(
        [
          ['Activo', 'active'],
          ['Pago pendiente', 'payment_pending'],
          ['Suspendido', 'suspended']
        ]
      )
    end
  end

  describe '#tenant_system_status_classes' do
    {
      TENANT_STATUS_ACTIVE => 'bg-emerald-50 text-emerald-700 ring-emerald-600/20',
      TENANT_PAYMENT_PENDING_STATUS => 'bg-yellow-50 text-yellow-800 ring-yellow-600/20',
      TENANT_SUSPENDED_STATUS => 'bg-red-50 text-red-700 ring-red-600/20',
    }.each do |status, classes|
      it "returns #{classes} for #{status}" do
        expect(helper.tenant_system_status_classes(status)).to eq(classes)
      end
    end

    it 'returns nil for an unknown status' do
      expect(helper.tenant_system_status_classes('unknown')).to be_nil
    end
  end
end

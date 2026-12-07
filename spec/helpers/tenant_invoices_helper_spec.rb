require 'rails_helper'

RSpec.describe TenantInvoicesHelper, type: :helper do
  describe '#tenant_invoice_status_classes' do
    {
      TENANT_INVOICE_DRAFT_STATUS => 'bg-gray-100 text-gray-700',
      TENANT_INVOICE_STRIPE_DRAFT_STATUS => 'bg-yellow-100 text-yellow-700',
      TENANT_INVOICE_OPEN_STATUS => 'bg-cyan-100 text-cyan-800',
      TENANT_INVOICE_PAID_STATUS => 'bg-green-100 text-green-700',
      TENANT_INVOICE_VOID_STATUS => 'bg-red-100 text-red-500',
      TENANT_INVOICE_UNCOLLECTIBLE_STATUS => 'bg-orange-100 text-orange-700'
    }.each do |status, classes|
      it "returns #{classes} for #{status}" do
        expect(helper.tenant_invoice_status_classes(status)).to eq(classes)
      end
    end

    it 'returns nil for an unknown status' do
      expect(helper.tenant_invoice_status_classes('unknown')).to be_nil
    end
  end
end

require 'rails_helper'

RSpec.describe TenantInvoiceItem, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:tenant_invoice) }
  end

  describe '#amount' do
    it 'converts amount_cents to dollars' do
      item = build(:tenant_invoice_item, amount_cents: 12_345)

      expect(item.amount).to eq(123.45)
    end

    it 'returns nil when amount_cents is nil' do
      item = build(:tenant_invoice_item, amount_cents: nil)

      expect(item.amount).to be_nil
    end
  end
end

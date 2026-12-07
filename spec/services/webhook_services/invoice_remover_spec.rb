require 'rails_helper'

RSpec.describe WebhookServices::InvoiceRemover do
  before { allow(Rails.logger).to receive(:info) }

  describe '#call' do
    context 'when the invoice exists' do
      let!(:tenant_invoice) { create(:tenant_invoice, invoice_suite_id: 'inv_123') }
      let!(:item) { create(:tenant_invoice_item, tenant_invoice:) }

      it 'destroys the invoice' do
        expect { described_class.new({ invoice: { id: 'inv_123' } }).call }
          .to change(TenantInvoice, :count).by(-1)
      end

      it 'destroys its items' do
        expect { described_class.new({ invoice: { id: 'inv_123' } }).call }
          .to change(TenantInvoiceItem, :count).by(-1)
      end

      it 'does not destroy other invoices' do
        other_invoice = create(:tenant_invoice, invoice_suite_id: 'inv_999')

        described_class.new({ invoice: { id: 'inv_123' } }).call

        expect(TenantInvoice.exists?(other_invoice.id)).to be(true)
      end
    end

    context 'when the invoice does not exist' do
      it 'does nothing and logs it' do
        expect(Rails.logger).to receive(:info).with(/did not find tenant invoice/)

        expect { described_class.new({ invoice: { id: 'missing' } }).call }
          .not_to change(TenantInvoice, :count)
      end
    end
  end
end

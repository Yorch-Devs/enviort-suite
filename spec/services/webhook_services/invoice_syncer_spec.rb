require 'rails_helper'

RSpec.describe WebhookServices::InvoiceSyncer do
  let(:invoice_payload) do
    {
      id: 'inv_suite_1',
      status: 'open',
      due_date: '2026-12-01',
      total_cents: 15_000,
      stripe_invoice_id: 'in_stripe_1',
      hosted_invoice_url: 'https://invoice.stripe.com/i/test',
      invoice_pdf: 'https://invoice.stripe.com/i/test/pdf',
      paid_at: nil,
      voided_at: nil,
      description: 'Suscripción mensual',
      invoice_number: 'INV-0001',
      invoice_items: [
        { description: 'Plan base', amount_cents: 10_000 },
        { description: 'Usuarios extra', amount_cents: 5_000 }
      ]
    }
  end

  let(:payload) { { invoice: invoice_payload } }

  before { allow(Rails.logger).to receive(:info) }

  describe '#call' do
    context 'when the invoice does not exist' do
      it 'creates the invoice with the payload data' do
        expect { described_class.new(payload).call }.to change(TenantInvoice, :count).by(1)

        invoice = TenantInvoice.find_by(invoice_suite_id: 'inv_suite_1')
        expect(invoice).to be_open
        expect(invoice.due_date).to eq(Date.new(2026, 12, 1))
        expect(invoice.total_cents).to eq(15_000)
        expect(invoice.stripe_invoice_id).to eq('in_stripe_1')
        expect(invoice.hosted_invoice_url).to eq('https://invoice.stripe.com/i/test')
        expect(invoice.invoice_pdf).to eq('https://invoice.stripe.com/i/test/pdf')
        expect(invoice.description).to eq('Suscripción mensual')
        expect(invoice.invoice_number).to eq('INV-0001')
      end

      it 'creates the invoice items' do
        described_class.new(payload).call

        items = TenantInvoice.find_by(invoice_suite_id: 'inv_suite_1').tenant_invoice_items
        expect(items.pluck(:description, :amount_cents)).to contain_exactly(
          ['Plan base', 10_000],
          ['Usuarios extra', 5_000]
        )
      end

      it 'works with the params coming from the webhook controller' do
        params = ActionController::Parameters.new(payload).permit!

        expect { described_class.new(params).call }.to change(TenantInvoiceItem, :count).by(2)
      end
    end

    context 'when the invoice already exists' do
      let!(:tenant_invoice) do
        create(:tenant_invoice, invoice_suite_id: 'inv_suite_1', status: TenantInvoice::TENANT_INVOICE_OPEN_STATUS, total_cents: 1_000)
      end
      let!(:old_item) { create(:tenant_invoice_item, tenant_invoice:, description: 'Concepto viejo') }

      it 'updates the invoice instead of creating a new one' do
        invoice_payload[:status] = 'paid'
        invoice_payload[:paid_at] = '2026-11-20 10:00:00'

        expect { described_class.new(payload).call }.not_to change(TenantInvoice, :count)

        tenant_invoice.reload
        expect(tenant_invoice).to be_paid
        expect(tenant_invoice.total_cents).to eq(15_000)
        expect(tenant_invoice.paid_at).to be_present
      end

      it 'replaces the old items with the new ones' do
        described_class.new(payload).call

        descriptions = tenant_invoice.reload.tenant_invoice_items.pluck(:description)
        expect(descriptions).to contain_exactly('Plan base', 'Usuarios extra')
        expect(TenantInvoiceItem.exists?(old_item.id)).to be(false)
      end

      it 'removes the items when the payload has none' do
        invoice_payload[:invoice_items] = []

        described_class.new(payload).call

        expect(tenant_invoice.reload.tenant_invoice_items).to be_empty
      end
    end

    context 'when the status is not valid' do
      it 'raises an error and does not save anything' do
        invoice_payload[:status] = 'canceled'

        expect { described_class.new(payload).call }.to raise_error(ArgumentError)
        expect(TenantInvoice.count).to eq(0)
        expect(TenantInvoiceItem.count).to eq(0)
      end
    end

    context 'when the invoice id is missing' do
      it 'raises an error and does not save anything' do
        invoice_payload[:id] = nil

        expect { described_class.new(payload).call }.to raise_error(ActiveRecord::RecordInvalid)
        expect(TenantInvoice.count).to eq(0)
      end
    end
  end
end

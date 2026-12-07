require 'rails_helper'

RSpec.describe TenantInvoice, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:tenant_invoice_items).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:invoice_suite_id) }
  end

  describe 'status enum' do
    it 'keeps the integer mapping stable' do
      expect(described_class.statuses).to eq(
        'draft' => 0, 'stripe_draft' => 1, 'open' => 2, 'paid' => 3, 'void' => 4, 'uncollectible' => 5
      )
    end
  end

  describe '.visible' do
    let!(:draft)        { create(:tenant_invoice, status: described_class::TENANT_INVOICE_DRAFT_STATUS) }
    let!(:stripe_draft) { create(:tenant_invoice, status: described_class::TENANT_INVOICE_STRIPE_DRAFT_STATUS) }
    let!(:open)         { create(:tenant_invoice, status: described_class::TENANT_INVOICE_OPEN_STATUS) }
    let!(:paid)         { create(:tenant_invoice, status: described_class::TENANT_INVOICE_PAID_STATUS) }

    it 'excludes draft invoices' do
      expect(described_class.visible).to contain_exactly(open, paid)
    end
  end

  describe '#due_date_formatted' do
    it 'formats the due date in spanish' do
      invoice = build(:tenant_invoice, due_date: Date.new(2026, 11, 16))

      expect(invoice.due_date_formatted).to eq('Lunes, Noviembre 16, 2026')
    end
  end

  describe '#paid_at_formatted' do
    it 'formats the paid date' do
      invoice = build(:tenant_invoice, paid_at: Time.zone.local(2026, 11, 16, 10, 0))

      expect(invoice.paid_at_formatted).to eq('Lunes, Noviembre 16, 2026')
    end

    it 'returns -- when there is no paid date' do
      expect(build(:tenant_invoice, paid_at: nil).paid_at_formatted).to eq('--')
    end
  end

  describe '#voided_at_formatted' do
    it 'formats the voided date' do
      invoice = build(:tenant_invoice, voided_at: Time.zone.local(2026, 11, 16, 10, 0))

      expect(invoice.voided_at_formatted).to eq('Lunes, Noviembre 16, 2026')
    end

    it 'returns -- when there is no voided date' do
      expect(build(:tenant_invoice, voided_at: nil).voided_at_formatted).to eq('--')
    end
  end

  describe '#payment_link_visible?' do
    let(:url) { 'https://pay.example.com' }

    it 'is true for open and paid invoices with a payment link' do
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_OPEN_STATUS, hosted_invoice_url: url)).to be_payment_link_visible
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_PAID_STATUS, hosted_invoice_url: url)).to be_payment_link_visible
    end

    it 'is false without a payment link' do
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_OPEN_STATUS, hosted_invoice_url: nil)).not_to be_payment_link_visible
    end

    it 'is false for other statuses' do
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_VOID_STATUS, hosted_invoice_url: url)).not_to be_payment_link_visible
    end
  end

  describe '#pdf_link_visible?' do
    let(:pdf) { 'https://pdf.example.com' }

    it 'is true for open and paid invoices with a pdf' do
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_OPEN_STATUS, invoice_pdf: pdf)).to be_pdf_link_visible
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_PAID_STATUS, invoice_pdf: pdf)).to be_pdf_link_visible
    end

    it 'is false without a pdf' do
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_PAID_STATUS, invoice_pdf: nil)).not_to be_pdf_link_visible
    end

    it 'is false for other statuses' do
      expect(build(:tenant_invoice, status: described_class::TENANT_INVOICE_UNCOLLECTIBLE_STATUS, invoice_pdf: pdf)).not_to be_pdf_link_visible
    end
  end

  describe '#total_amount' do
    it 'converts total_cents to dollars' do
      expect(build(:tenant_invoice, total_cents: 12_345).total_amount).to eq(123.45)
    end

    it 'returns nil when total_cents is nil' do
      expect(build(:tenant_invoice, total_cents: nil).total_amount).to be_nil
    end
  end

  describe '#status_formatted' do
    {
      TENANT_INVOICE_DRAFT_STATUS => 'Borrador',
      TENANT_INVOICE_STRIPE_DRAFT_STATUS => 'Borrador en Stripe',
      TENANT_INVOICE_OPEN_STATUS => 'Abierta',
      TENANT_INVOICE_PAID_STATUS => 'Pagada',
      TENANT_INVOICE_VOID_STATUS => 'Anulada',
      TENANT_INVOICE_UNCOLLECTIBLE_STATUS => 'Incobrable'
    }.each do |status, label|
      it "returns #{label} for #{status}" do
        expect(build(:tenant_invoice, status:).status_formatted).to eq(label)
      end
    end
  end
end

class TenantInvoice < ApplicationRecord
  include TenantMixins::InvoiceStatuses

  has_many :tenant_invoice_items, dependent: :destroy

  validates :invoice_suite_id, presence: true

  enum status: ALL_TENANT_INVOICE_STATUSES

  scope :visible, -> { where.not(status: TENANT_INVOICE_HIDDEN_STATUSES) }

  def due_date_formatted
    I18n.l(due_date.to_time, format: :long)
  end

  def open_at_formatted
    open_at ? I18n.l(open_at.to_time, format: :long) : '--'
  end

  def paid_at_formatted
    paid_at ? I18n.l(paid_at.to_time, format: :long) : '--'
  end

  def voided_at_formatted
    voided_at ? I18n.l(voided_at.to_time, format: :long) : '--'
  end

  def payment_link_visible?
    [TENANT_INVOICE_OPEN_STATUS, TENANT_INVOICE_PAID_STATUS].include?(status) && hosted_invoice_url.present?
  end

  def pdf_link_visible?
    [TENANT_INVOICE_OPEN_STATUS, TENANT_INVOICE_PAID_STATUS].include?(status) && invoice_pdf.present?
  end

  def total_amount
    total_cents.nil? ? nil : total_cents / 100.0
  end

  def status_formatted
    case status
    when TENANT_INVOICE_DRAFT_STATUS then 'Borrador'
    when TENANT_INVOICE_STRIPE_DRAFT_STATUS then 'Borrador en Stripe'
    when TENANT_INVOICE_OPEN_STATUS then 'Abierta'
    when TENANT_INVOICE_PAID_STATUS then 'Pagada'
    when TENANT_INVOICE_VOID_STATUS then 'Anulada'
    when TENANT_INVOICE_UNCOLLECTIBLE_STATUS then 'Incobrable'
    end
  end
end

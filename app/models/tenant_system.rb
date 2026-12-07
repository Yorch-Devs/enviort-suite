class TenantSystem < ApplicationRecord
  include TenantMixins::Statuses

  validates :zone_fee, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :overweight_limit_lb, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :overweight_fee_per_lb, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  enum status: ALL_TENANT_STATUSES

  def status_formatted
    case status
    when TENANT_STATUS_ACTIVE then 'Activo'
    when TENANT_PAYMENT_PENDING_STATUS then 'Pago pendiente'
    when TENANT_SUSPENDED_STATUS then 'Suspendido'
    else status
    end
  end

  def accessible?
    active? || payment_pending?
  end
end

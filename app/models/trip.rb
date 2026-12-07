class Trip < ApplicationRecord
  validates :date, presence: true, uniqueness: true

  has_many :shipments, dependent: :destroy
  has_many :expenses, dependent: :destroy
  has_many :packages, through: :shipments, dependent: :destroy

  def date_readable
    I18n.l(date.to_time, format: :long)
  end

  def shipments_registered
    @shipments_registered ||= shipments.registered
  end

  def pending_shipments
    @pending_shipments ||= shipments.draft
  end

  def packages_registered
    @packages_registered ||= packages.merge(shipments_registered)
  end

  def revenue_registered
    @revenue_registered ||= shipments_registered.joins(:packages).sum('packages.price + packages.insurance_cost + packages.zone_fee + packages.overweight_fee')
  end

  def total_paid_registered
    @total_paid_registered ||= shipments_registered.joins(:payments).sum('payments.amount')
  end

  def expenses_registered
    @expenses_registered ||= expenses.sum(:amount)
  end

  def no_shipments_registered?
    !shipments_registered.exists?
  end
end

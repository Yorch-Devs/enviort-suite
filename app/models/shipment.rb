class Shipment < ApplicationRecord
  include PaymentsMixins::AvailablePaymentMethodsMixin
  include RecipientsMixins::DeliveryTypesMixin
  include RecipientsMixins::StatesMixin
  include ShipmentsMixins::StatusesMixin

  DEFAULT_PAYMENT_AMOUNT = 0

  has_one_attached :qrcode
  has_many :packages, dependent: :destroy
  has_many :payments, dependent: :destroy

  belongs_to :trip
  belongs_to :user
  belongs_to :recipient, optional: true
  belongs_to :customer, optional: true

  before_destroy :purge_qrcode

  enum status: ALL_SHIPMENT_STATUSES
  enum recipient_delivery_type: ALL_RECIPIENT_DELIVERY_TYPES

  scope :registered, -> { not_draft }
  scope :registered_per_day, ->(date) { registered.where(registered_at: date.all_day) }

  def user_name
    user.name
  end

  def trip_readable
    trip.date_readable
  end

  def registered_at_readable
    registered_at.present? ? I18n.l(registered_at.to_time, format: :long) : '--'
  end

  def shipment_number_readable
    shipment_number.blank? ? '--' : shipment_number
  end

  def status_readable
    case status
    when SHIPMENT_DRAFT_STATUS then 'Borrador'
    when SHIPMENT_SAVED_STATUS then 'Guardado'
    when SHIPMENT_EDITABLE_STATUS then 'Editando'
    end
  end

  def not_saved?
    draft? || editable?
  end

  def ready_to_register?
    customer.present? && recipient.present? && draft? && packages.any?
  end

  def total_sold
    packages.sum(&:total_price)
  end

  def total_paid
    payments.sum(&:amount)
  end

  def remaining_balance
    total_sold - total_paid
  end

  def pending_for_payment?
    remaining_balance.positive?
  end

  def total_paid_by_cash
    payments_by_method[CASH_PAYMENT_METHOD] || DEFAULT_PAYMENT_AMOUNT
  end

  def total_paid_by_zelle
    payments_by_method[ZELLE_PAYMENT_METHOD] || DEFAULT_PAYMENT_AMOUNT
  end

  def total_paid_by_card
    payments_by_method[CARD_PAYMENT_METHOD] || DEFAULT_PAYMENT_AMOUNT
  end

  def customer_full_number
    "+#{customer_phone_code} #{customer_phone}" if customer.present?
  end

  def recipient_address
    if home?
      "#{recipient_home_address} #{recipient_zip_code} #{recipient_city} #{mexico_state_readable(recipient_state)}"
    else
      "#{recipient_pickup_location} #{recipient_city} #{mexico_state_readable(recipient_state)}"
    end
  end

  private

  def payments_by_method
    payments
      .group(:payment_method)
      .sum(:amount)
  end

  def purge_qrcode
    qrcode.purge if qrcode.attached?
  end
end

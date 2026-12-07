class Customer < ApplicationRecord
  include CustomersMixins::PhoneCodesMixin

  MAX_PHONE_LENGTH = 10

  validates :name, :phone, :phone_code, presence: true
  validates :phone, numericality: { only_integer: true, message: 'debe tener solo números' }, if: :phone
  validates :phone, length: { is: MAX_PHONE_LENGTH }, uniqueness: true, if: :phone
  validates :phone_code, inclusion: { in: ALL_CUSTOMER_PHONE_CODE }, if: :phone_code

  has_many :shipments, dependent: :destroy

  def created_at_readable
    I18n.l(created_at, format: :long)
  end

  def last_shipment_date
    last_shipment.blank? ? '--' :  I18n.l(last_shipment.created_at, format: :long)
  end

  def total_shipments_registered_count
    @total_shipments_registered_count ||= shipments_registered.count
  end

  def shipments_registered
    @shipments_registered ||= shipments
                              .includes(:recipient, :user, :trip)
                              .registered
                              .order(created_at: :desc)
  end

  def no_shipments_registered?
    !shipments_registered.exists?
  end

  private

  def last_shipment
    shipments_registered.first
  end
end

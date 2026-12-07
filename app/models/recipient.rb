class Recipient < ApplicationRecord
  include RecipientsMixins::StatesMixin
  include RecipientsMixins::DeliveryTypesMixin

  MAX_PHONE_LENGTH = 10

  validates :name, :delivery_type, :city, :state, presence: true
  validates :phone, numericality: { only_integer: true, message: 'debe tener solo números' }, if: -> { phone.present? }
  validates :phone, length: { is: MAX_PHONE_LENGTH }, if: -> { phone.present? }

  validate :valid_states, if: :state

  validates :home_address, :zip_code, presence: true, if: -> { delivery_type&.eql? RECIPIENTS_DELIVERY_TYPE_AS_HOME }
  validates :pickup_location, presence: true, if: -> { delivery_type&.eql? RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP }

  has_many :shipments, dependent: :destroy

  enum delivery_type: ALL_RECIPIENT_DELIVERY_TYPES

  def destination_address
    return pickup_location if pick_up?

    home_address
  end

  def delivery_type_humanize
    return 'Recoger en oficinas' if pick_up?

    'Casa'
  end

  def created_at_readable
    I18n.l(created_at, format: :long)
  end

  def last_shipment_date
    last_shipment.blank? ? '--' : I18n.l(last_shipment.created_at, format: :long)
  end

  def total_shipments_registered_count
    @total_shipments_registered_count ||= shipments_registered.count
  end

  def shipments_registered
    @shipments_registered ||= shipments
                              .registered
                              .includes(:customer, :trip, :user)
                              .order(created_at: :desc)
  end

  def no_shipments_registered?
    !shipments_registered.exists?
  end

  def zip_code_readable
    zip_code.blank? ? '--' : zip_code
  end

  private

  def valid_states
    return if MEXICO_STATES.include?(state)

    errors.add(:state, :invalid_state)
  end

  def last_shipment
    shipments_registered.first
  end
end

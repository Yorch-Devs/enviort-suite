module ShipmentsForms
  class UpdateRecipient < BaseForm
    include RecipientsMixins::StatesMixin
    include RecipientsMixins::DeliveryTypesMixin

    MAX_PHONE_LENGTH = 10

    attribute :name,            :string
    attribute :phone,           :string
    attribute :city,            :string
    attribute :state,           :string
    attribute :zip_code,        :string
    attribute :delivery_type,   :string
    attribute :pickup_location, :string
    attribute :home_address,    :string
    attribute :recipient
    attribute :shipment

    validates :recipient, :shipment, :name, :phone, :city, :state, :delivery_type, presence: true
    validates :phone, length: { is: MAX_PHONE_LENGTH }, if: -> { phone.present? }
    validates :phone, numericality: { only_integer: true, message: 'debe tener solo números' }, if: -> { phone.present? }
    validates :zip_code, :home_address, presence: true, if: -> { delivery_type&.eql? RECIPIENTS_DELIVERY_TYPE_AS_HOME }
    validates :pickup_location, presence: true, if: -> { delivery_type&.eql? RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP }
    validate :valid_states, if: -> { state.present? }

    def update
      valid? ? perform : false
    end

    private

    def perform
      ActiveRecord::Base.transaction do
        recipient.name                       = name
        recipient.phone                      = phone
        recipient.city                       = city
        recipient.state                      = state
        recipient.zip_code                   = zip_code
        recipient.delivery_type              = delivery_type
        recipient.pickup_location            = pickup_location
        recipient.home_address               = home_address
        recipient.save!

        shipment.recipient                   = recipient
        shipment.recipient_name              = name
        shipment.recipient_phone             = phone
        shipment.recipient_city              = city
        shipment.recipient_state             = state
        shipment.recipient_zip_code          = zip_code
        shipment.recipient_delivery_type     = delivery_type
        shipment.recipient_pickup_location   = pickup_location
        shipment.recipient_home_address      = home_address
        shipment.save!
      end
    end

    def valid_states
      return if MEXICO_STATES.include?(state)

      errors.add(:state, :invalid_state)
    end
  end
end

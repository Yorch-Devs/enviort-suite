module ShipmentsForms
  class AddRecipient < BaseForm
    include RecipientsMixins::DeliveryTypesMixin

    MAX_PHONE_LENGTH  = 10

    attribute :shipment
    attribute :recipient_id
    attribute :name,            :string
    attribute :phone,           :string
    attribute :city,            :string
    attribute :state,           :string
    attribute :zip_code,        :string
    attribute :delivery_type,   :string
    attribute :pickup_location, :string
    attribute :home_address,    :string

    validates :shipment, presence: true
    validates :name, :city, :state, :delivery_type, presence: true, if: -> { recipient_id.blank? }
    validates :phone, length: { is: MAX_PHONE_LENGTH }, if: -> { phone.present? }
    validates :phone, numericality: { only_integer: true, message: 'debe tener solo números' }, if: -> { phone.present? }
    validates :zip_code, :home_address, presence: true, if: -> { delivery_type&.eql? RECIPIENTS_DELIVERY_TYPE_AS_HOME }
    validates :pickup_location, presence: true, if: -> { delivery_type&.eql? RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP }

    def update
      valid? ? perform : false
    end

    private

    def perform
      shipment.update(
        recipient:,
        recipient_name: recipient.name,
        recipient_phone: recipient.phone,
        recipient_city: recipient.city,
        recipient_state: recipient.state,
        recipient_zip_code: recipient.zip_code,
        recipient_delivery_type: recipient.delivery_type,
        recipient_home_address: recipient.home_address,
        recipient_pickup_location: recipient.pickup_location,
      )
    end

    def recipient
      @recipient ||= begin
        return Recipient.find(recipient_id) if recipient_id

        recipient = Recipient.new(name:, phone:, city:, state:, delivery_type:)
        recipient.zip_code        = zip_code if zip_code.present?
        recipient.home_address    = home_address if home_address.present?
        recipient.pickup_location = pickup_location if pickup_location.present?
        recipient.save
        recipient
      end
    end
  end
end

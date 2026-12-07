module ShipmentsForms
  class UpdateCustomer < BaseForm
    include CustomersMixins::PhoneCodesMixin

    MAX_PHONE_LENGTH = 10

    attribute :name,       :string
    attribute :phone,      :string
    attribute :phone_code, :string
    attribute :address,      :string
    attribute :notes,      :string
    attribute :customer
    attribute :shipment

    validates :customer, :shipment, :name, :phone, :phone_code, presence: true
    validates :phone, length: { is: MAX_PHONE_LENGTH }, if: -> { phone.present? }
    validates :phone, numericality: { only_integer: true, message: 'debe tener solo números' }, if: -> { phone.present? }
    validates :phone_code, inclusion: { in: ALL_CUSTOMER_PHONE_CODE }, if: -> { phone_code.present? }
    validate :phone_already_exists?, if: -> { phone.present? }

    def update
      valid? ? perform : false
    end

    private

    def perform
      ActiveRecord::Base.transaction do
        customer.name                 = name
        customer.phone                = phone
        customer.phone_code           = phone_code
        customer.address              = address
        customer.notes                = notes
        customer.save!

        shipment.customer             = customer
        shipment.customer_name        = name
        shipment.customer_phone       = phone
        shipment.customer_phone_code  = phone_code
        shipment.customer_address     = address
        shipment.customer_notes       = notes
        shipment.save!
      end
    end

    def phone_already_exists?
      return unless Customer.where(phone:).where.not(id: customer&.id).exists?

      errors.add(:phone, :phone_exists)
    end
  end
end

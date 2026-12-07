module ShipmentsForms
  class AddCustomer < BaseForm
    include CustomersMixins::PhoneCodesMixin

    MAX_PHONE_LENGTH  = 10

    attribute :shipment
    attribute :customer_id
    attribute :name,        :string
    attribute :phone,       :string
    attribute :phone_code,  :string
    attribute :address,     :string
    attribute :notes,       :string

    validates :shipment, presence: true
    validates :name, :phone, :phone_code, presence: true, if: -> { customer_id.blank? }
    validates :phone, length: { is: MAX_PHONE_LENGTH }, if: -> { phone.present? }
    validates :phone, numericality: { only_integer: true, message: 'debe tener solo números' }, if: -> { phone.present? }
    validates :phone_code, inclusion: { in: ALL_CUSTOMER_PHONE_CODE }, if: -> { phone_code.present? }
    validate :phone_already_exists?, if: -> { phone.present? }

    def update
      valid? ? perform : false
    end

    private

    def perform
      shipment.update(
        customer:,
        customer_name: customer.name,
        customer_phone: customer.phone,
        customer_phone_code: customer.phone_code,
        customer_address: customer.address,
        customer_notes: customer.notes,
      )
    end

    def customer
      @customer ||= begin
        return Customer.find(customer_id) if customer_id

        customer = Customer.new(name:, phone:, phone_code:, address:, notes:)
        customer.save
        customer
      end
    end

    def phone_already_exists?
      errors.add(:phone, :phone_exists) if Customer.exists?(phone:)
    end
  end
end

module PaymentsForms
  class CreatePayment < BaseForm
    include PaymentsMixins::AvailablePaymentMethodsMixin

    MINIMUM_AMOUNT_ALLOWED = 0

    attribute :shipment
    attribute :payment
    attribute :payment_method,  :string
    attribute :amount,          :decimal

    validates :shipment, :payment_method, :amount, presence: true
    validates :amount, comparison: { greater_than: MINIMUM_AMOUNT_ALLOWED }, if: -> { amount.present? }
    validate :amount_does_not_exceed, if: -> { amount.present? && shipment.present? }
    validate :payment_method_allowed?, if: -> { payment_method.present? }

    def save
      valid? ? perform : false
    end

    private

    def perform
      payment = shipment.payments.new(amount:, payment_method:)
      payment.save
      self.payment = payment
    end

    def payment_method_allowed?
      return if ALL_PAYMENT_METHODS.include?(payment_method)

      errors.add(:payment_method, :invalid_payment_method)
    end

    def amount_does_not_exceed
      return if amount <= shipment.remaining_balance

      errors.add(:amount, :amount_exceed)
    end
  end
end

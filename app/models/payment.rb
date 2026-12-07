class Payment < ApplicationRecord
  include PaymentsMixins::AvailablePaymentMethodsMixin

  belongs_to :shipment

  enum payment_method: ALL_PAYMENT_METHODS

  def created_at_readable
    created_at.strftime('%A, %B %d, %Y')
  end

  def method_readable
    case payment_method
    when CARD_PAYMENT_METHOD then 'Tarjeta'
    when CASH_PAYMENT_METHOD then 'Efectivo'
    when ZELLE_PAYMENT_METHOD then 'Zelle'
    end
  end
end

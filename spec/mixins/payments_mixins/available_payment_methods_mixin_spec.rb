require 'rails_helper'

RSpec.describe PaymentsMixins::AvailablePaymentMethodsMixin do
  describe 'constants' do
    it 'includes all payment methods in ALL_PAYMENT_METHODS, in order' do
      expect(ALL_PAYMENT_METHODS).to eq(
        [CASH_PAYMENT_METHOD, CARD_PAYMENT_METHOD, ZELLE_PAYMENT_METHOD]
      )
    end

    it 'freezes ALL_PAYMENT_METHODS' do
      expect(ALL_PAYMENT_METHODS).to be_frozen
    end
  end
end

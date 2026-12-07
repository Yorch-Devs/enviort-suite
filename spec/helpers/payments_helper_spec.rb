require 'rails_helper'

RSpec.describe PaymentsHelper, type: :helper do
  describe '#payment_method_readable' do
    {
      CASH_PAYMENT_METHOD  => 'Efectivo',
      CARD_PAYMENT_METHOD  => 'Tarjeta',
      ZELLE_PAYMENT_METHOD => 'Zelle'
    }.each do |payment_method, expected_text|
      it "returns '#{expected_text}' for #{payment_method}" do
        expect(helper.payment_method_readable(payment_method)).to eq(expected_text)
      end
    end

    it 'returns nil for an unknown payment method' do
      expect(helper.payment_method_readable('NOT_A_REAL_METHOD')).to be_nil
    end
  end
end

require 'rails_helper'

RSpec.describe Payment, type: :model do
  subject(:payment) { create(:payment) }

  describe 'associations' do
    it { is_expected.to belong_to(:shipment) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:payment_method).with_values(ALL_PAYMENT_METHODS) }
  end

  describe '#created_at_readable' do
    it 'formats created_at as a full date string' do
      expect(payment.created_at_readable).to eq(payment.created_at.strftime('%A, %B %d, %Y'))
    end
  end

  describe '#method_readable' do
    {
      CARD_PAYMENT_METHOD  => 'Tarjeta',
      CASH_PAYMENT_METHOD  => 'Efectivo',
      ZELLE_PAYMENT_METHOD => 'Zelle'
    }.each do |payment_method, expected_text|
      it "returns '#{expected_text}' for #{payment_method}" do
        payment.payment_method = payment_method
        expect(payment.method_readable).to eq(expected_text)
      end
    end
  end
end

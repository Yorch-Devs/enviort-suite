require 'rails_helper'

RSpec.describe PaymentsForms::CreatePayment, type: :form do
  let(:shipment) { create(:shipment) }
  let!(:package) { create(:package, shipment:, price: 500) }
  let(:payment_method) { CASH_PAYMENT_METHOD }
  let(:amount) { 100 }
  let(:options) { { shipment:, payment_method:, amount: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:shipment) }
    it { is_expected.to respond_to(:payment) }
    it { is_expected.to respond_to(:payment_method) }
    it { is_expected.to respond_to(:amount) }
  end

  describe 'validations' do
    it 'validates presence of shipment' do
      klazz.shipment = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of payment_method' do
      klazz.payment_method = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of amount' do
      klazz.amount = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if amount is less than or equal to 0' do
      klazz.amount = 0
      expect(klazz.valid?).to be_falsey
    end

    context 'when amount exceeds the remaining balance' do
      let(:amount) { 600 }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds amount_exceed error' do
        klazz.valid?
        expect(klazz.errors[:amount]).to include('es mayor al monto pendiente por pagar')
      end
    end

    context 'when amount equals the remaining balance' do
      let(:amount) { 500 }

      it 'is valid' do
        expect(klazz.valid?).to be_truthy
      end
    end

    context 'when there are previous payments reducing the remaining balance' do
      before { create(:payment, shipment:, amount: 400) }

      it 'is invalid if amount exceeds what is left' do
        klazz.amount = 150
        expect(klazz.valid?).to be_falsey
      end

      it 'is valid if amount fits what is left' do
        klazz.amount = 100
        expect(klazz.valid?).to be_truthy
      end
    end

    context 'when payment_method is not allowed' do
      let(:payment_method) { 'BITCOIN' }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds invalid_payment_method error' do
        klazz.valid?
        expect(klazz.errors[:payment_method]).to include('es invalido')
      end
    end

    context 'when payment_method is card' do
      let(:payment_method) { CARD_PAYMENT_METHOD }

      it 'is valid' do
        expect(klazz.valid?).to be_truthy
      end
    end

    context 'when payment_method is zelle' do
      let(:payment_method) { ZELLE_PAYMENT_METHOD }

      it 'is valid' do
        expect(klazz.valid?).to be_truthy
      end
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.amount = nil
      expect(klazz.save).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.save).to be_truthy
    end

    it 'creates a new payment' do
      expect { klazz.save }.to change { shipment.payments.count }.by(1)
    end

    it 'sets the payment amount' do
      klazz.save
      expect(klazz.payment.amount.to_i).to eq(amount)
    end

    it 'sets the payment method' do
      klazz.save
      expect(klazz.payment.payment_method).to eq(payment_method)
    end
  end
end

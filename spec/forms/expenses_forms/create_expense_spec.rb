require 'rails_helper'

RSpec.describe ExpensesForms::CreateExpense, type: :form do
  let(:trip) { create(:trip) }
  let(:title) { 'Pagos USA' }
  let(:amount) { 100 }
  let(:options) { { title:, amount:, trip: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:trip) }
    it { is_expected.to respond_to(:title) }
    it { is_expected.to respond_to(:amount) }
    it { is_expected.to respond_to(:expense) }
  end

  describe 'validations' do
    it 'validates presence of trip' do
      klazz.trip = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of title' do
      klazz.title = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of amount' do
      klazz.amount = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if amount is less than 0' do
      klazz.amount = 0
      expect(klazz.valid?).to be_falsey
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.title = nil
      expect(klazz.save).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.save).to be_truthy
    end

    it 'creates a new expense' do
      expect { klazz.save }.to change { trip.expenses.count }.by(1)
    end
  end
end

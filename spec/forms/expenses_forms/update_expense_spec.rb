require 'rails_helper'

RSpec.describe ExpensesForms::UpdateExpense, type: :form do
  let(:trip) { create(:trip) }
  let(:expense) { create(:expense, trip:) }
  let(:title) { 'Pagos USA' }
  let(:amount) { 100 }
  let(:options) { { title:, amount:, trip:, expense: } }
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

  describe '#update' do
    it 'returns false if invalid' do
      klazz.title = nil
      expect(klazz.update).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.update).to be_truthy
    end

    it 'updates the title of the expense' do
      expect { klazz.update }.to change { expense.reload.title }.to(title)
    end

    it 'updates the amount of the expense' do
      expect { klazz.update }.to change { expense.reload.amount.to_i }.to(amount)
    end

    it 'does not create a new expense record' do
      expense.reload
      expect { klazz.update }.not_to change { trip.expenses.count }
    end
  end
end

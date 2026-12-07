require 'rails_helper'

RSpec.describe CustomersQueries::SearchCustomers, type: :query do
  let(:options) { { name:, phone: } }
  let(:name) { nil }
  let(:phone) { nil }
  let(:klazz) { described_class.new(options) }

  describe '#call' do
    context 'when no filters are given' do
      let!(:customer_a) { create(:customer, name: 'Ana Garcia', phone: '1111111111') }
      let!(:customer_b) { create(:customer, name: 'Bruno Perez', phone: '2222222222') }

      it 'returns all customers ordered by name ascending' do
        expect(klazz.call).to eq([customer_a, customer_b])
      end
    end

    context 'when filtering by name' do
      let(:name) { 'Mar' }
      let!(:matching_customer) { create(:customer, name: 'Maria Perez', phone: '1111111111') }
      let!(:non_matching_customer) { create(:customer, name: 'Bruno Perez', phone: '2222222222') }

      it 'returns only customers whose name starts with the given value' do
        expect(klazz.call).to contain_exactly(matching_customer)
      end

      it 'is case insensitive' do
        klazz_upcase = described_class.new(name: 'MAR', phone: nil)
        expect(klazz_upcase.call).to contain_exactly(matching_customer)
      end
    end

    context 'when filtering by phone' do
      let(:phone) { '555' }
      let!(:matching_customer) { create(:customer, name: 'Ana Garcia', phone: '5551234567') }
      let!(:non_matching_customer) { create(:customer, name: 'Bruno Perez', phone: '2223334444') }

      it 'returns only customers whose phone starts with the given value' do
        expect(klazz.call).to contain_exactly(matching_customer)
      end
    end

    context 'when filtering by both name and phone' do
      let(:name) { 'Ana' }
      let(:phone) { '555' }
      let!(:matching_customer) { create(:customer, name: 'Ana Garcia', phone: '5551234567') }
      let!(:matching_name_only) { create(:customer, name: 'Ana Lopez', phone: '2223334444') }
      let!(:matching_phone_only) { create(:customer, name: 'Bruno Perez', phone: '5559998888') }

      it 'returns only customers matching both filters' do
        expect(klazz.call).to contain_exactly(matching_customer)
      end
    end

    context 'when there are more than MAX_CUSTOMERS_TO_SHOW results' do
      before do
        15.times { |i| create(:customer, name: "Customer #{i}", phone: i.to_s.rjust(10, '0')) }
      end

      it 'limits the results to MAX_CUSTOMERS_TO_SHOW' do
        expect(klazz.call.count).to eq(described_class::MAX_CUSTOMERS_TO_SHOW)
      end
    end
  end
end

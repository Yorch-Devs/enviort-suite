require 'rails_helper'

RSpec.describe RecipientsQueries::SearchRecipients, type: :query do
  let(:options) { { name:, phone:, zip_code: } }
  let(:name) { nil }
  let(:phone) { nil }
  let(:zip_code) { nil }
  let(:klazz) { described_class.new(options) }

  describe '#call' do
    context 'when no filters are given' do
      let!(:recipient_a) { create(:recipient, name: 'Ana Garcia', phone: '1111111111', zip_code: '11111') }
      let!(:recipient_b) { create(:recipient, name: 'Bruno Perez', phone: '2222222222', zip_code: '22222') }

      it 'returns all recipients ordered by name ascending' do
        expect(klazz.call).to eq([recipient_a, recipient_b])
      end
    end

    context 'when filtering by name' do
      let(:name) { 'Mar' }
      let!(:matching_recipient) { create(:recipient, name: 'Maria Perez', phone: '1111111111', zip_code: '11111') }
      let!(:non_matching_recipient) { create(:recipient, name: 'Bruno Perez', phone: '2222222222', zip_code: '22222') }

      it 'returns only recipients whose name starts with the given value' do
        expect(klazz.call).to contain_exactly(matching_recipient)
      end

      it 'is case insensitive' do
        klazz_upcase = described_class.new(name: 'MAR', phone: nil, zip_code: nil)
        expect(klazz_upcase.call).to contain_exactly(matching_recipient)
      end
    end

    context 'when filtering by phone' do
      let(:phone) { '555' }
      let!(:matching_recipient) { create(:recipient, name: 'Ana Garcia', phone: '5551234567', zip_code: '11111') }
      let!(:non_matching_recipient) { create(:recipient, name: 'Bruno Perez', phone: '2223334444', zip_code: '22222') }

      it 'returns only recipients whose phone starts with the given value' do
        expect(klazz.call).to contain_exactly(matching_recipient)
      end
    end

    context 'when filtering by zip_code' do
      let(:zip_code) { '641' }
      let!(:matching_recipient) { create(:recipient, name: 'Ana Garcia', phone: '1111111111', zip_code: '64100') }
      let!(:non_matching_recipient) { create(:recipient, name: 'Bruno Perez', phone: '2222222222', zip_code: '78000') }

      it 'returns only recipients whose zip_code starts with the given value' do
        expect(klazz.call).to contain_exactly(matching_recipient)
      end
    end

    context 'when filtering by name, phone and zip_code' do
      let(:name) { 'Ana' }
      let(:phone) { '555' }
      let(:zip_code) { '641' }
      let!(:matching_recipient) { create(:recipient, name: 'Ana Garcia', phone: '5551234567', zip_code: '64100') }
      let!(:matching_name_only) { create(:recipient, name: 'Ana Lopez', phone: '2223334444', zip_code: '78000') }
      let!(:matching_phone_only) { create(:recipient, name: 'Bruno Perez', phone: '5559998888', zip_code: '78000') }
      let!(:matching_zip_only) { create(:recipient, name: 'Bruno Perez', phone: '2223334444', zip_code: '64199') }

      it 'returns only recipients matching all filters' do
        expect(klazz.call).to contain_exactly(matching_recipient)
      end
    end

    context 'when there are more than MAX_RECIPIENTS_TO_SHOW results' do
      before do
        15.times { |i| create(:recipient, name: "Recipient #{i}", phone: i.to_s.rjust(10, '0'), zip_code: i.to_s.rjust(5, '0')) }
      end

      it 'limits the results to MAX_RECIPIENTS_TO_SHOW' do
        expect(klazz.call.count).to eq(described_class::MAX_RECIPIENTS_TO_SHOW)
      end
    end
  end
end

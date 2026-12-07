require 'rails_helper'

RSpec.describe ShipmentsQueries::ShipmentsFilter, type: :query do
  let(:trip)      { create(:trip) }
  let(:owner)     { create(:user) }
  let(:employee)  { create(:user, role: USER_EMPLOYEE_ROLE) }
  let!(:shipment1) { create(:shipment, trip:, user: employee) }
  let!(:shipment2) { create(:shipment, trip:, user: owner) }

  describe '#call' do
    context 'when filtering by employee' do
      let(:options) { { trip:, user: employee } }
      let(:query)   { described_class.new(options) }

      it 'returns only shipments created by the employee' do
        expect(query.call).to contain_exactly(shipment1)
      end
    end

    context 'when filtering by owner' do
      let(:options) { { trip:, user: owner } }
      let(:query)   { described_class.new(options) }

      it 'returns all shipments created without filtering by employee' do
        expect(query.call).to contain_exactly(shipment1, shipment2)
      end
    end

    context 'when trip is blank' do
      let(:options) { { trip: nil, user: employee } }
      let(:query)   { described_class.new(options) }

      it 'returns an empty array' do
        expect(query.call).to eq([])
      end
    end

    context 'when user is nil' do
      let(:options) { { trip:, user: nil } }
      let(:query)   { described_class.new(options) }

      it 'returns all shipments for the trip' do
        expect(query.call).to contain_exactly(shipment1, shipment2)
      end
    end
  end
end

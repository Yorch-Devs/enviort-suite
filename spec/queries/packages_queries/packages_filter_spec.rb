require 'rails_helper'

RSpec.describe PackagesQueries::PackagesFilter, type: :query do
  let(:trip)     { create(:trip) }
  let(:owner)    { create(:user) }
  let(:employee) { create(:user, role: USER_EMPLOYEE_ROLE) }
  let(:employee_shipment) { create(:shipment, trip:, user: employee) }
  let(:owner_shipment)    { create(:shipment, trip:, user: owner) }

  let!(:employee_package) { create(:package, shipment: employee_shipment, created_at: 1.day.ago) }
  let!(:owner_package)    { create(:package, shipment: owner_shipment, created_at: Time.current) }

  describe '#call' do
    context 'when filtering by employee' do
      let(:options) { { trip:, user: employee } }
      let(:query) { described_class.new(options) }

      it 'returns only packages of shipments created by the employee' do
        expect(query.call).to contain_exactly(employee_package)
      end
    end

    context 'when filtering by owner' do
      let(:options) { { trip:, user: owner } }
      let(:query) { described_class.new(options) }

      it 'returns all packages of the trip' do
        expect(query.call).to contain_exactly(employee_package, owner_package)
      end

      it 'orders packages by created_at ascending' do
        expect(query.call).to eq([employee_package, owner_package])
      end
    end

    context 'when the package belongs to another trip' do
      let(:other_trip) { create(:trip, date: trip.date + 15.days) }
      let!(:other_package) { create(:package, shipment: create(:shipment, trip: other_trip, user: owner)) }
      let(:options) { { trip:, user: owner } }
      let(:query) { described_class.new(options) }

      it 'does not return it' do
        expect(query.call).not_to include(other_package)
      end
    end

    context 'when trip is blank' do
      let(:options) { { trip: nil, user: employee } }
      let(:query) { described_class.new(options) }

      it 'returns an empty array' do
        expect(query.call).to eq([])
      end
    end

    context 'when user is nil' do
      let(:options) { { trip:, user: nil } }
      let(:query) { described_class.new(options) }

      it 'returns all packages of the trip' do
        expect(query.call).to contain_exactly(employee_package, owner_package)
      end
    end
  end
end

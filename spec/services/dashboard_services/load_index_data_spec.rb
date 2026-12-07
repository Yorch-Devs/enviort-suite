require 'rails_helper'

RSpec.describe DashboardServices::LoadIndexData, type: :query do
  let(:today_date) { Date.new(2026, 9, 15) }
  let(:klazz) { described_class.new(today_date) }

  describe '#call' do
    describe 'trips' do
      let!(:recent_trip) { create(:trip, date: today_date - 10.days) }
      let!(:old_trip) { create(:trip, date: today_date - 40.days) }

      it 'returns only trips from the last 30 days' do
        expect(klazz.call[:trips]).to contain_exactly(recent_trip)
      end
    end

    describe 'products' do
      let!(:recent_product) { create(:product, created_at: today_date - 10.days) }
      let!(:old_product) { create(:product, created_at: today_date - 40.days) }

      it 'returns only products created in the last 30 days' do
        expect(klazz.call[:products]).to contain_exactly(recent_product)
      end
    end

    describe 'customers' do
      let!(:recent_customer) { create(:customer, created_at: today_date - 10.days) }
      let!(:old_customer) { create(:customer, created_at: today_date - 40.days) }

      it 'returns only customers created in the last 30 days' do
        expect(klazz.call[:customers]).to contain_exactly(recent_customer)
      end
    end

    describe 'shipments' do
      let(:trip) { create(:trip) }
      let!(:recent_registered_shipment) do
        create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1, registered_at: today_date - 10.days)
      end
      let!(:old_registered_shipment) do
        create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 2, registered_at: today_date - 40.days)
      end
      let!(:recent_unregistered_shipment) do
        create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS, registered_at: nil)
      end

      it 'returns only registered shipments from the last 30 days' do
        expect(klazz.call[:shipments]).to contain_exactly(recent_registered_shipment)
      end
    end

    context 'when there is no recent data' do
      it 'returns empty collections for all keys' do
        result = klazz.call

        expect(result[:trips]).to be_empty
        expect(result[:products]).to be_empty
        expect(result[:shipments]).to be_empty
        expect(result[:customers]).to be_empty
      end
    end
  end
end

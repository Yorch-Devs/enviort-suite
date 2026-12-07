require 'rails_helper'

RSpec.describe ShipmentsHelper, type: :helper do
  describe '#shipment_status_style' do
    it 'returns the classes for draft status' do
      expect(helper.shipment_status_style(SHIPMENT_DRAFT_STATUS))
        .to eq('px-3 py-1 border rounded-full text-xs uppercase text-gray-500 border-gray-400 bg-gray-50')
    end

    it 'returns the classes for saved status' do
      expect(helper.shipment_status_style(SHIPMENT_SAVED_STATUS))
        .to eq('px-3 py-1 border rounded-full text-xs uppercase text-green-500 border-green-400 bg-green-50')
    end

    it 'returns the classes for editable status' do
      expect(helper.shipment_status_style(SHIPMENT_EDITABLE_STATUS))
        .to eq('px-3 py-1 border rounded-full text-xs uppercase text-blue-500 border-blue-400 bg-blue-50')
    end

    it 'returns nil for an unknown status' do
      expect(helper.shipment_status_style('not_a_real_status')).to be_nil
    end
  end

    describe '#shipment_back_path' do
    let(:user)         { instance_double(User) }
    let!(:past_trip)    { create(:trip, date: Date.current - 15.days) }
    let!(:current_trip) { create(:trip, date: Date.current) }

    before do
      def helper.current_user; end

      allow(helper).to receive(:current_user).and_return(user)
      allow(user).to receive(:can?).with(TRIPS_READ).and_return(true)
    end

    context 'when the shipment belongs to the current trip' do
      let(:shipment) { build(:shipment, trip: current_trip) }

      it 'returns the shipments index path' do
        expect(helper.shipment_back_path(shipment)).to eq(shipments_path)
      end
    end

    context 'when the shipment belongs to a past trip' do
      let(:shipment) { build(:shipment, trip: past_trip) }

      it 'returns the path of its trip' do
        expect(helper.shipment_back_path(shipment)).to eq(trip_path(past_trip))
      end

      context 'when the user cannot read trips' do
        before { allow(user).to receive(:can?).with(TRIPS_READ).and_return(false) }

        it 'returns the shipments index path' do
          expect(helper.shipment_back_path(shipment)).to eq(shipments_path)
        end
      end
    end
  end
end

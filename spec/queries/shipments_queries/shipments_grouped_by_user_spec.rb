require 'rails_helper'

RSpec.describe ShipmentsQueries::ShipmentsGroupedByUser, type: :query do
  describe '#call' do
    context 'when there are shipments from a single user' do
      let(:user) { create(:user) }

      before do
        create(:shipment, user:)
        create(:shipment, user:)
      end

      it 'returns the count of shipments grouped by user_id' do
        result = described_class.new(Shipment.all).call
        expect(result).to eq({ user.id => 2 })
      end
    end

    context 'when there are shipments from multiple users' do
      let(:user_one) { create(:user) }
      let(:user_two) { create(:user) }

      before do
        create(:shipment, user: user_one)
        create(:shipment, user: user_one)
        create(:shipment, user: user_two)
      end

      it 'returns the count of shipments grouped by each user_id' do
        result = described_class.new(Shipment.all).call

        expect(result).to eq(
          {
            user_one.id => 2,
            user_two.id => 1
          }
        )
      end
    end

    context 'when the shipments scope excludes some shipments' do
      let(:user) { create(:user) }
      let!(:included_shipment) { create(:shipment, user:) }
      let!(:excluded_shipment) { create(:shipment, user:) }

      it 'only counts shipments within the given scope' do
        result = described_class.new(Shipment.where(id: included_shipment.id)).call
        expect(result).to eq({ user.id => 1 })
      end
    end

    context 'when there are no shipments' do
      it 'returns an empty hash' do
        result = described_class.new(Shipment.none).call
        expect(result).to eq({})
      end
    end
  end
end

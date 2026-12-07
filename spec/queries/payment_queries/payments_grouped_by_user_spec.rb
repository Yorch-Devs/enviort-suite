require 'rails_helper'

RSpec.describe PaymentsQueries::PaymentsGroupedByUser, type: :query do
  let(:trip) { create(:trip) }

  describe '#call' do
    context 'when there are payments from a single user' do
      let(:user) { create(:user) }
      let(:shipment) { create(:shipment, trip:, user:) }

      before do
        create(:payment, shipment:, amount: 100)
        create(:payment, shipment:, amount: 50)
      end

      it 'returns the total amount grouped by user_id' do
        result = described_class.new(Shipment.where(id: shipment.id)).call
        expect(result).to eq({ user.id => 150 })
      end
    end

    context 'when there are payments from multiple users' do
      let(:user_one) { create(:user) }
      let(:user_two) { create(:user, name: 'Juana perez', email: 'juana@gmail.com') }
      let(:customer) { create(:customer) }
      let(:shipment_one) { create(:shipment, trip:, customer:, user: user_one) }
      let(:shipment_two) { create(:shipment, trip:, customer:, user: user_two) }

      before do
        create(:payment, shipment: shipment_one, amount: 100)
        create(:payment, shipment: shipment_two, amount: 200)
      end

      it 'returns the total amount grouped by each user_id' do
        shipments = Shipment.where(id: [shipment_one.id, shipment_two.id])
        result = described_class.new(shipments).call

        expect(result).to eq(
          {
            user_one.id => 100,
            user_two.id => 200
          }
        )
      end
    end

    context 'when the shipments scope excludes a payment' do
      let(:user) { create(:user) }
      let(:customer) { create(:customer) }
      let(:included_shipment) { create(:shipment, trip:, customer:, user:) }
      let(:excluded_shipment) { create(:shipment, trip:, customer:, user:) }

      before do
        create(:payment, shipment: included_shipment, amount: 100)
        create(:payment, shipment: excluded_shipment, amount: 999)
      end

      it 'only sums payments belonging to the given shipments scope' do
        result = described_class.new(Shipment.where(id: included_shipment.id)).call
        expect(result).to eq({ user.id => 100 })
      end
    end

    context 'when there are no payments' do
      let(:user) { create(:user) }
      let(:shipment) { create(:shipment, trip:, user:) }

      it 'returns an empty hash' do
        result = described_class.new(Shipment.where(id: shipment.id)).call
        expect(result).to eq({})
      end
    end
  end
end

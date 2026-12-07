require 'rails_helper'

RSpec.describe ShipmentsQueries::LoadReceiptData, type: :query do
  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:) }
  let(:klazz) { described_class.new(shipment) }

  describe '#call' do
    let!(:package_one) { create(:package, shipment:, price: 100, created_at: 2.days.ago) }
    let!(:package_two) { create(:package, shipment:, price: 200, created_at: 1.day.ago) }

    it 'returns the packages ordered by created_at ascending' do
      expect(klazz.call[:packages]).to eq([package_one, package_two])
    end

    it 'returns the total spent as the sum of package prices' do
      expect(klazz.call[:total_spent]).to eq(300)
    end

    it 'returns the shipment_number' do
      expect(klazz.call[:shipment_number]).to eq(shipment.shipment_number)
    end

    it 'returns the trip_readable' do
      expect(klazz.call[:trip_readable]).to eq(shipment.trip_readable)
    end

    it 'returns the registered_at_readable' do
      expect(klazz.call[:registered_at_readable]).to eq(shipment.registered_at_readable)
    end

    it 'returns the qrcode' do
      expect(klazz.call[:qrcode]).to eq(shipment.qrcode)
    end

    context 'when customer_name is present' do
      it 'returns the customer_name' do
        expect(klazz.call[:customer_name]).to eq(shipment.customer_name)
      end
    end

    context 'when customer_name is blank' do
      before { shipment.update_column(:customer_name, nil) }

      it 'returns --' do
        expect(klazz.call[:customer_name]).to eq('--')
      end
    end

    context 'when recipient_name is present' do
      it 'returns the recipient_name' do
        expect(klazz.call[:recipient_name]).to eq(shipment.recipient_name)
      end
    end

    context 'when recipient_name is blank' do
      before { shipment.update_column(:recipient_name, nil) }

      it 'returns --' do
        expect(klazz.call[:recipient_name]).to eq('--')
      end
    end

    it 'returns the recipient_address' do
      expect(klazz.call[:recipient_address]).to eq(shipment.recipient_address)
    end

    context 'when a package has insurance' do
      before { package_one.update!(insurance_cost: 20) }

      it 'includes the insurance cost in the total spent' do
        expect(klazz.call[:total_spent]).to eq(320)
      end
    end
  end
end

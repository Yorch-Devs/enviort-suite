require 'rails_helper'

RSpec.describe ReportsQueries::UsersSales::LoadShowData, type: :query do
  let(:user) { create(:user) }
  let(:report_date) { Date.new(2026, 9, 10) }
  let(:options) { { user:, report_date: } }
  let(:klazz) { described_class.new(options) }

  describe '#call' do
    context 'when there are no shipments for that day' do
      it 'returns zero for all totals' do
        result = klazz.call

        expect(result[:total_paid]).to eq(0)
        expect(result[:total_paid_by_cash]).to eq(0)
        expect(result[:total_paid_by_zelle]).to eq(0)
        expect(result[:total_paid_by_card]).to eq(0)
      end

      it 'returns an empty shipments collection' do
        expect(klazz.call[:shipments]).to be_empty
      end
    end

    context 'when there are registered shipments with payments on that day' do
      let(:trip) { create(:trip) }
      let(:shipment) do
        create(:shipment, trip:, user:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1, registered_at: report_date.noon)
      end

      before do
        create(:payment, shipment:, amount: 100, payment_method: CASH_PAYMENT_METHOD)
        create(:payment, shipment:, amount: 50, payment_method: CARD_PAYMENT_METHOD)
        create(:payment, shipment:, amount: 25, payment_method: ZELLE_PAYMENT_METHOD)
      end

      it 'returns the total paid across all methods' do
        expect(klazz.call[:total_paid]).to eq(175)
      end

      it 'returns the total paid by cash' do
        expect(klazz.call[:total_paid_by_cash]).to eq(100)
      end

      it 'returns the total paid by card' do
        expect(klazz.call[:total_paid_by_card]).to eq(50)
      end

      it 'returns the total paid by zelle' do
        expect(klazz.call[:total_paid_by_zelle]).to eq(25)
      end

      it 'includes the shipment in the shipments collection' do
        expect(klazz.call[:shipments]).to contain_exactly(shipment)
      end
    end

    context 'when the shipment is not registered (no shipment_number)' do
      let(:trip) { create(:trip) }
      let(:shipment) { create(:shipment, trip:, user:, status: SHIPMENT_DRAFT_STATUS, registered_at: nil) }

      before { create(:payment, shipment:, amount: 100, payment_method: CASH_PAYMENT_METHOD) }

      it 'does not include those payments in the totals' do
        expect(klazz.call[:total_paid]).to eq(0)
      end

      it 'does not include the shipment' do
        expect(klazz.call[:shipments]).to be_empty
      end
    end

    context 'when the shipment is registered on a different day' do
      let(:trip) { create(:trip) }
      let(:shipment) do
        create(:shipment, trip:, user:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1, registered_at: (report_date + 1.day).noon)
      end

      before { create(:payment, shipment:, amount: 100, payment_method: CASH_PAYMENT_METHOD) }

      it 'does not include those payments in the totals' do
        expect(klazz.call[:total_paid]).to eq(0)
      end

      it 'does not include the shipment' do
        expect(klazz.call[:shipments]).to be_empty
      end
    end

    context 'when the shipment belongs to a different user' do
      let(:other_user) { create(:user, name: 'Juana', email: 'juana@gmail.com') }
      let(:trip) { create(:trip) }
      let(:shipment) do
        create(:shipment, trip:, user: other_user, status: SHIPMENT_SAVED_STATUS, shipment_number: 1, registered_at: report_date.noon)
      end

      before { create(:payment, shipment:, amount: 100, payment_method: CASH_PAYMENT_METHOD) }

      it 'does not include those payments in the totals' do
        expect(klazz.call[:total_paid]).to eq(0)
      end

      it 'does not include the shipment' do
        expect(klazz.call[:shipments]).to be_empty
      end
    end
  end
end

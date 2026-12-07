require 'rails_helper'

RSpec.describe Trip, type: :model do
  subject(:trip) { create(:trip) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:date) }
    it { is_expected.to validate_uniqueness_of(:date) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:shipments).dependent(:destroy) }
    it { is_expected.to have_many(:expenses).dependent(:destroy) }
    it { is_expected.to have_many(:packages).through(:shipments) }
  end

  describe '#date_readable' do
    it 'returns the date formatted with the long I18n format' do
      expect(trip.date_readable).to eq(I18n.l(trip.date.to_time, format: :long))
    end
  end

  describe '#shipments_registered' do
    let(:user) { create(:user) }
    let(:customer) { create(:customer) }
    let!(:registered_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
    let!(:draft_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_DRAFT_STATUS) }

    it 'returns only the registered shipments' do
      expect(trip.shipments_registered).to contain_exactly(registered_shipment)
    end
  end

  describe '#no_shipments_registered?' do
    context 'when there are no registered shipments' do
      it 'returns true' do
        expect(trip.no_shipments_registered?).to be_truthy
      end
    end

    context 'when there is at least one registered shipment' do
      let!(:shipment) { create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }

      it 'returns false' do
        expect(trip.no_shipments_registered?).to be_falsey
      end
    end
  end

  describe '#pending_shipments' do
    let!(:registered_shipment) { create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
    let!(:draft_shipment) { create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS) }

    it 'returns only the draft shipments' do
      expect(trip.pending_shipments).to contain_exactly(draft_shipment)
    end
  end

  describe '#packages_registered' do
    let!(:registered_shipment) { create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
    let!(:draft_shipment) { create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS) }
    let!(:registered_package) { create(:package, shipment: registered_shipment) }
    let!(:draft_package) { create(:package, shipment: draft_shipment) }

    it 'returns only the packages of registered shipments' do
      expect(trip.packages_registered).to contain_exactly(registered_package)
    end

    it 'does not include packages of other trips' do
      other_shipment = create(:shipment, status: SHIPMENT_SAVED_STATUS, shipment_number: 1)
      other_package = create(:package, shipment: other_shipment)

      expect(trip.packages_registered).not_to include(other_package)
    end
  end

  describe '#revenue_registered' do
    let!(:registered_shipment) { create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
    let!(:draft_shipment) { create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS) }

    context 'when there are no registered shipments with packages' do
      it 'returns 0' do
        expect(trip.revenue_registered).to eq(0)
      end
    end

    context 'when there are packages' do
      before do
        create(:package, shipment: registered_shipment, price: 100)
        create(:package, shipment: registered_shipment, price: 50)
        create(:package, shipment: draft_shipment, price: 999)
      end

      it 'sums only the packages prices of registered shipments' do
        expect(trip.revenue_registered).to eq(150)
      end

      it 'includes the insurance cost of registered packages' do
        create(:package, shipment: registered_shipment, price: 30, insurance_cost: 20)

        expect(trip.revenue_registered).to eq(200)
      end
    end
  end

  describe '#total_paid_registered' do
    let!(:registered_shipment) { create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
    let!(:draft_shipment) { create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS) }

    context 'when there are no payments' do
      it 'returns 0' do
        expect(trip.total_paid_registered).to eq(0)
      end
    end

    context 'when there are payments' do
      before do
        create(:payment, shipment: registered_shipment, amount: 80)
        create(:payment, shipment: registered_shipment, amount: 20)
        create(:payment, shipment: draft_shipment, amount: 999)
      end

      it 'sums only the payments of registered shipments' do
        expect(trip.total_paid_registered).to eq(100)
      end
    end
  end

  describe '#expenses_registered' do
    context 'when there are no expenses' do
      it 'returns 0' do
        expect(trip.expenses_registered).to eq(0)
      end
    end

    context 'when there are expenses' do
      before do
        create(:expense, trip:, amount: 200)
        create(:expense, trip:, amount: 300)
        create(:expense, amount: 999)
      end

      it 'sums only the expenses of this trip' do
        expect(trip.expenses_registered).to eq(500)
      end
    end
  end
end

require 'rails_helper'

RSpec.describe Customer, type: :model do
  subject(:customer) { create(:customer) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:phone) }
    it { is_expected.to validate_presence_of(:phone_code) }

    it {
      expect(subject).to validate_numericality_of(:phone)
        .only_integer
        .with_message('debe tener solo números')
    }

    it { is_expected.to validate_length_of(:phone).is_equal_to(Customer::MAX_PHONE_LENGTH) }
    it { is_expected.to validate_uniqueness_of(:phone).case_insensitive }
    it { is_expected.to validate_inclusion_of(:phone_code).in_array(ALL_CUSTOMER_PHONE_CODE) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:shipments).dependent(:destroy) }
  end

  describe '#created_at_readable' do
    it 'returns the created_at date formatted with the long I18n format' do
      expect(customer.created_at_readable).to eq(I18n.l(customer.created_at, format: :long))
    end
  end

  describe '#last_shipment_date' do
    context 'when there are no registered shipments' do
      it 'returns --' do
        expect(customer.last_shipment_date).to eq('--')
      end
    end

    context 'when there are registered shipments' do
      let!(:shipment) { create(:shipment, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }

      it 'returns the created_at date of the most recent shipment' do
        expect(customer.last_shipment_date).to eq(I18n.l(shipment.created_at, format: :long))
      end
    end
  end

  describe '#total_shipments_registered_count' do
    context 'when there are no registered shipments' do
      it 'returns 0' do
        expect(customer.total_shipments_registered_count).to eq(0)
      end
    end

    context 'when there are registered shipments' do
      let(:trip) { create(:trip) }
      let(:user) { create(:user) }
      let!(:registered_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
      let!(:draft_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_DRAFT_STATUS) }

      it 'returns only the count of registered shipments' do
        expect(customer.total_shipments_registered_count).to eq(1)
      end
    end
  end

  describe '#shipments_registered' do
    let(:trip) { create(:trip) }
    let(:user) { create(:user) }
    let!(:registered_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
    let!(:draft_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_DRAFT_STATUS) }

    it 'returns only the registered shipments' do
      expect(customer.shipments_registered).to contain_exactly(registered_shipment)
    end

    it 'orders shipments by created_at descending' do
      older_shipment = registered_shipment
      newer_shipment = create(:shipment, trip:, user:, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 2, created_at: 1.day.from_now)

      expect(customer.reload.shipments_registered).to eq([newer_shipment, older_shipment])
    end
  end

  describe '#no_shipments_registered?' do
    context 'when there are no registered shipments' do
      it 'returns true' do
        expect(customer.no_shipments_registered?).to be_truthy
      end
    end

    context 'when there is at least one registered shipment' do
      let!(:shipment) { create(:shipment, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }

      it 'returns false' do
        expect(customer.no_shipments_registered?).to be_falsey
      end
    end
  end
end

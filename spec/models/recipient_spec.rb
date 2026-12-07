require 'rails_helper'

RSpec.describe Recipient, type: :model do
  subject(:recipient) { create(:recipient) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:delivery_type) }
    it { is_expected.to validate_presence_of(:city) }
    it { is_expected.to validate_presence_of(:state) }

    it {
      expect(subject).to validate_numericality_of(:phone)
        .only_integer
        .with_message('debe tener solo números')
    }

    it { is_expected.to validate_length_of(:phone).is_equal_to(Recipient::MAX_PHONE_LENGTH) }

    it 'validates that state is a valid mexican state' do
      recipient.state = 'NOT_A_REAL_STATE'
      expect(recipient.valid?).to be_falsey
    end

    it 'adds invalid_state error when state is not valid' do
      recipient.state = 'NOT_A_REAL_STATE'
      recipient.valid?
      expect(recipient.errors[:state]).to include('es invalido')
    end

    context 'when delivery_type is home' do
      it { is_expected.to validate_presence_of(:home_address) }
      it { is_expected.to validate_presence_of(:zip_code) }
    end

    context 'when delivery_type is pick_up' do
      subject(:recipient) { create(:recipient, :deliver_as_pickup) }

      it { is_expected.to validate_presence_of(:pickup_location) }

      it 'does not require home_address' do
        recipient.home_address = nil
        expect(recipient.valid?).to be_truthy
      end

      it 'does not require zip_code' do
        recipient.zip_code = nil
        expect(recipient.valid?).to be_truthy
      end
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:shipments).dependent(:destroy) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:delivery_type).with_values(ALL_RECIPIENT_DELIVERY_TYPES) }
  end

  describe '#destination_address' do
    context 'when delivery_type is pick_up' do
      subject(:recipient) { create(:recipient, :deliver_as_pickup) }

      it 'returns the pickup_location' do
        expect(recipient.destination_address).to eq(recipient.pickup_location)
      end
    end

    context 'when delivery_type is home' do
      it 'returns the home_address' do
        expect(recipient.destination_address).to eq(recipient.home_address)
      end
    end
  end

  describe '#delivery_type_humanize' do
    context 'when delivery_type is pick_up' do
      subject(:recipient) { create(:recipient, :deliver_as_pickup) }

      it 'returns Recoger en oficinas' do
        expect(recipient.delivery_type_humanize).to eq('Recoger en oficinas')
      end
    end

    context 'when delivery_type is home' do
      it 'returns Casa' do
        expect(recipient.delivery_type_humanize).to eq('Casa')
      end
    end
  end

  describe '#created_at_readable' do
    it 'returns the created_at date formatted with the long I18n format' do
      expect(recipient.created_at_readable).to eq(I18n.l(recipient.created_at, format: :long))
    end
  end

  describe '#last_shipment_date' do
    context 'when there are no registered shipments' do
      it 'returns --' do
        expect(recipient.last_shipment_date).to eq('--')
      end
    end

    context 'when there are registered shipments' do
      let!(:shipment) { create(:shipment, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }

      it 'returns the created_at date of the most recent shipment' do
        expect(recipient.last_shipment_date).to eq(I18n.l(shipment.created_at, format: :long))
      end
    end
  end

  describe '#total_shipments_registered_count' do
    context 'when there are no registered shipments' do
      it 'returns 0' do
        expect(recipient.total_shipments_registered_count).to eq(0)
      end
    end

    context 'when there are registered shipments' do
      let(:trip) { create(:trip) }
      let(:user) { create(:user) }
      let(:customer) { create(:customer) }
      let!(:registered_shipment) { create(:shipment, trip:, user:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
      let!(:draft_shipment) { create(:shipment, trip:, user:, customer:, recipient:, status: SHIPMENT_DRAFT_STATUS) }

      it 'returns only the count of registered shipments' do
        expect(recipient.total_shipments_registered_count).to eq(1)
      end
    end
  end

  describe '#shipments_registered' do
    let(:trip) { create(:trip) }
    let(:user) { create(:user) }
    let(:customer) { create(:customer) }
    let!(:registered_shipment) { create(:shipment, trip:, user:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
    let!(:draft_shipment) { create(:shipment, trip:, user:, customer:, recipient:, status: SHIPMENT_DRAFT_STATUS) }

    it 'returns only the registered shipments' do
      expect(recipient.shipments_registered).to contain_exactly(registered_shipment)
    end

    it 'orders shipments by created_at descending' do
      older_shipment = registered_shipment
      newer_shipment = create(:shipment, trip:, user:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 2, created_at: 1.day.from_now)

      expect(recipient.reload.shipments_registered).to eq([newer_shipment, older_shipment])
    end
  end

  describe '#no_shipments_registered?' do
    context 'when there are no registered shipments' do
      it 'returns true' do
        expect(recipient.no_shipments_registered?).to be_truthy
      end
    end

    context 'when there is at least one registered shipment' do
      let!(:shipment) { create(:shipment, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }

      it 'returns false' do
        expect(recipient.no_shipments_registered?).to be_falsey
      end
    end
  end

  describe '#zip_code_readable' do
    context 'when zip_code is blank' do
      it 'returns --' do
        recipient.zip_code = nil
        expect(recipient.zip_code_readable).to eq('--')
      end
    end

    context 'when zip_code is present' do
      it 'returns the zip_code' do
        expect(recipient.zip_code_readable).to eq(recipient.zip_code)
      end
    end
  end
end

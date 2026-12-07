require 'rails_helper'

RSpec.describe ShipmentsForms::AddRecipient, type: :form do
  let(:shipment) { create(:shipment) }
  let(:name)          { 'Anthony Gordon' }
  let(:phone)         { '1234567890' }
  let(:city)          { 'SAN_LUIS_POTOSÍ' }
  let(:state)         { 'SAN_LUIS_POTOSÍ' }
  let(:delivery_type) { RECIPIENTS_DELIVERY_TYPE_AS_HOME }
  let(:home_address)  { 'Street 133 My dummy home address' }
  let(:zip_code)      { '12312' }
  let(:options) { { shipment:, name:, phone:, city:, state:, delivery_type:, home_address:, zip_code: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:shipment) }
    it { is_expected.to respond_to(:recipient_id) }
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:phone) }
    it { is_expected.to respond_to(:city) }
    it { is_expected.to respond_to(:state) }
    it { is_expected.to respond_to(:zip_code) }
    it { is_expected.to respond_to(:delivery_type) }
    it { is_expected.to respond_to(:pickup_location) }
    it { is_expected.to respond_to(:home_address) }
  end

  describe 'validations' do
    it 'validates presence of shipment' do
      klazz.shipment = nil
      expect(klazz.valid?).to be_falsey
    end

    context 'when recipient_id is blank' do
      it 'validates presence of name' do
        klazz.name = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'validates presence of city' do
        klazz.city = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'validates presence of state' do
        klazz.state = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'validates presence of delivery_type' do
        klazz.delivery_type = nil
        expect(klazz.valid?).to be_falsey
      end
    end

    context 'when recipient_id is present' do
      let(:recipient) { create(:recipient) }
      let(:options) { { shipment:, recipient_id: recipient.id } }

      it 'does not require name, city, state or delivery_type' do
        expect(klazz.valid?).to be_truthy
      end
    end

    it 'validates the length of phone' do
      klazz.phone = '12345'
      expect(klazz.valid?).to be_falsey
    end

    it 'validates that phone only contains numbers' do
      klazz.phone = 'abcdefghij'
      expect(klazz.valid?).to be_falsey
    end

    it 'adds a custom message if phone is not numeric' do
      klazz.phone = 'abcdefghij'
      klazz.valid?
      expect(klazz.errors[:phone]).to include('debe tener solo números')
    end

    context 'when delivery_type is home' do
      it 'is valid when zip_code and home_address are present' do
        expect(klazz.valid?).to be_truthy
      end

      it 'validates presence of zip_code' do
        klazz.zip_code = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'validates presence of home_address' do
        klazz.home_address = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'does not require pickup_location' do
        klazz.pickup_location = nil
        expect(klazz.valid?).to be_truthy
      end
    end

    context 'when delivery_type is pick_up' do
      let(:delivery_type)   { RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP }
      let(:pickup_location) { 'Warehouse 1' }
      let(:home_address)    { nil }
      let(:zip_code)        { nil }
      let(:options) { { shipment:, name:, phone:, city:, state:, delivery_type:, pickup_location: } }

      it 'is valid when pickup_location is present' do
        expect(klazz.valid?).to be_truthy
      end

      it 'validates presence of pickup_location' do
        klazz.pickup_location = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'does not require zip_code or home_address' do
        expect(klazz.valid?).to be_truthy
      end
    end
  end

  describe '#update' do
    it 'returns false if invalid' do
      klazz.name = nil
      expect(klazz.update).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.update).to be_truthy
    end

    context 'when recipient_id is not given' do
      it 'creates a new recipient' do
        shipment.reload
        expect { klazz.update }.to change(Recipient, :count).by(1)
      end

      it 'sets the shipment recipient_name' do
        klazz.update
        expect(shipment.reload.recipient_name).to eq(name)
      end

      it 'sets the shipment recipient_phone' do
        klazz.update
        expect(shipment.reload.recipient_phone).to eq(phone)
      end

      it 'sets the shipment recipient_city' do
        klazz.update
        expect(shipment.reload.recipient_city).to eq(city)
      end

      it 'sets the shipment recipient_state' do
        klazz.update
        expect(shipment.reload.recipient_state).to eq(state)
      end

      it 'sets the shipment recipient_delivery_type' do
        klazz.update
        expect(shipment.reload.recipient_delivery_type).to eq(delivery_type)
      end

      it 'sets the shipment recipient_home_address' do
        klazz.update
        expect(shipment.reload.recipient_home_address).to eq(home_address)
      end

      it 'sets the shipment recipient_zip_code' do
        klazz.update
        expect(shipment.reload.recipient_zip_code).to eq(zip_code)
      end

      context 'when delivery_type is pick_up' do
        let(:delivery_type)   { RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP }
        let(:pickup_location) { 'Warehouse 1' }
        let(:home_address)    { nil }
        let(:zip_code)        { nil }
        let(:options) { { shipment:, name:, phone:, city:, state:, delivery_type:, pickup_location: } }

        it 'sets the shipment recipient_pickup_location' do
          klazz.update
          expect(shipment.reload.recipient_pickup_location).to eq(pickup_location)
        end

        it 'does not set a home_address on the recipient' do
          klazz.update
          expect(shipment.reload.recipient.home_address).to be_nil
        end
      end
    end

    context 'when recipient_id is given' do
      let(:recipient) { create(:recipient, name: 'Existing Recipient', city: 'GUADALAJARA') }
      let(:options) { { shipment:, recipient_id: recipient.id } }

      it 'does not create a new recipient' do
        recipient.reload
        shipment.reload
        expect { klazz.update }.not_to change(Recipient, :count)
      end

      it 'sets the shipment recipient_name from the existing recipient' do
        klazz.update
        expect(shipment.reload.recipient_name).to eq(recipient.name)
      end

      it 'sets the shipment recipient_city from the existing recipient' do
        klazz.update
        expect(shipment.reload.recipient_city).to eq(recipient.city)
      end

      it 'sets the shipment recipient to the existing recipient' do
        klazz.update
        expect(shipment.reload.recipient).to eq(recipient)
      end
    end
  end
end

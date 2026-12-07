require 'rails_helper'

RSpec.describe ShipmentsForms::UpdateRecipient, type: :form do
  let(:recipient) { create(:recipient, name: 'Old Name', city: 'OLD_CITY', state: 'SAN_LUIS_POTOSÍ') }
  let(:shipment) { create(:shipment, recipient:) }
  let(:name) { 'Anthony Gordon' }
  let(:phone) { '1234567891' }
  let(:city) { 'MONTERREY' }
  let(:state) { 'NUEVO_LEÓN' }
  let(:delivery_type) { RECIPIENTS_DELIVERY_TYPE_AS_HOME }
  let(:home_address) { 'Street 200 New address' }
  let(:zip_code) { '64000' }
  let(:options) { { shipment:, recipient:, name:, phone:, city:, state:, delivery_type:, home_address:, zip_code: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:phone) }
    it { is_expected.to respond_to(:city) }
    it { is_expected.to respond_to(:state) }
    it { is_expected.to respond_to(:zip_code) }
    it { is_expected.to respond_to(:delivery_type) }
    it { is_expected.to respond_to(:pickup_location) }
    it { is_expected.to respond_to(:home_address) }
    it { is_expected.to respond_to(:recipient) }
    it { is_expected.to respond_to(:shipment) }
  end

  describe 'validations' do
    it 'validates presence of recipient' do
      klazz.recipient = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of shipment' do
      klazz.shipment = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of name' do
      klazz.name = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of phone' do
      klazz.phone = nil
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

    it 'validates that state is a valid mexican state' do
      klazz.state = 'NOT_A_REAL_STATE'
      expect(klazz.valid?).to be_falsey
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
      let(:options) { { shipment:, recipient:, name:, phone:, city:, state:, delivery_type:, pickup_location: } }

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

    it 'does not create a new recipient' do
      shipment.reload
      expect { klazz.update }.not_to change(Recipient, :count)
    end

    it 'updates the name of the recipient' do
      expect { klazz.update }.to change { recipient.reload.name }.to(name)
    end

    it 'updates the phone of the recipient' do
      expect { klazz.update }.to change { recipient.reload.phone }.to(phone)
    end

    it 'updates the city of the recipient' do
      expect { klazz.update }.to change { recipient.reload.city }.to(city)
    end

    it 'updates the state of the recipient' do
      expect { klazz.update }.to change { recipient.reload.state }.to(state)
    end

    it 'updates the delivery_type of the recipient' do
      klazz.update
      expect(recipient.reload.delivery_type).to eq(delivery_type)
    end

    it 'updates the home_address of the recipient' do
      expect { klazz.update }.to change { recipient.reload.home_address }.to(home_address)
    end

    it 'updates the zip_code of the recipient' do
      expect { klazz.update }.to change { recipient.reload.zip_code }.to(zip_code)
    end

    it 'keeps the shipment associated to the same recipient' do
      klazz.update
      expect(shipment.reload.recipient).to eq(recipient)
    end

    it 'updates the shipment recipient_name' do
      klazz.update
      expect(shipment.reload.recipient_name).to eq(name)
    end

    it 'updates the shipment recipient_phone' do
      klazz.update
      expect(shipment.reload.recipient_phone).to eq(phone)
    end

    it 'updates the shipment recipient_city' do
      klazz.update
      expect(shipment.reload.recipient_city).to eq(city)
    end

    it 'updates the shipment recipient_state' do
      klazz.update
      expect(shipment.reload.recipient_state).to eq(state)
    end

    it 'updates the shipment recipient_delivery_type' do
      klazz.update
      expect(shipment.reload.recipient_delivery_type).to eq(delivery_type)
    end

    it 'updates the shipment recipient_home_address' do
      klazz.update
      expect(shipment.reload.recipient_home_address).to eq(home_address)
    end

    context 'when switching from pick_up to home delivery' do
      let(:recipient) { create(:recipient, :deliver_as_pickup) }

      it 'clears the pickup_location' do
        expect { klazz.update }.to change { recipient.reload.pickup_location }.to(nil)
      end

      it 'sets the home_address' do
        expect { klazz.update }.to change { recipient.reload.home_address }.to(home_address)
      end
    end

    context 'when switching from home to pick_up delivery' do
      let(:delivery_type)   { RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP }
      let(:pickup_location) { 'Warehouse 1' }
      let(:home_address)    { nil }
      let(:zip_code)        { nil }
      let(:options) { { shipment:, recipient:, name:, phone:, city:, state:, delivery_type:, pickup_location: } }

      it 'clears the home_address' do
        expect { klazz.update }.to change { recipient.reload.home_address }.to(nil)
      end

      it 'clears the zip_code' do
        expect { klazz.update }.to change { recipient.reload.zip_code }.to(nil)
      end

      it 'sets the pickup_location' do
        expect { klazz.update }.to change { recipient.reload.pickup_location }.to(pickup_location)
      end
    end
  end
end

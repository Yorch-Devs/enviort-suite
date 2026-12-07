require 'rails_helper'

RSpec.describe ShipmentsForms::AddCustomer, type: :form do
  let(:shipment) { create(:shipment) }
  let(:name)       { 'Maria Perez' }
  let(:phone)      { '1234567890' }
  let(:phone_code) { '521' }
  let(:address) { 'My new address' }
  let(:notes) { 'New notes' }
  let(:options) { { shipment:, name:, phone:, phone_code:, address:, notes: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:shipment) }
    it { is_expected.to respond_to(:customer_id) }
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:phone) }
    it { is_expected.to respond_to(:phone_code) }
    it { is_expected.to respond_to(:address) }
    it { is_expected.to respond_to(:notes) }
  end

  describe 'validations' do
    it 'validates presence of shipment' do
      klazz.shipment = nil
      expect(klazz.valid?).to be_falsey
    end

    context 'when customer_id is blank' do
      it 'validates presence of name' do
        klazz.name = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'validates presence of phone' do
        klazz.phone = nil
        expect(klazz.valid?).to be_falsey
      end

      it 'validates presence of phone_code' do
        klazz.phone_code = nil
        expect(klazz.valid?).to be_falsey
      end
    end

    context 'when customer_id is present' do
      let(:customer) { create(:customer, phone: '1231231231') }
      let(:options) { { shipment:, customer_id: customer.id } }

      it 'does not require name, phone or phone_code' do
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

    it 'validates that phone_code is included in the allowed list' do
      klazz.phone_code = '+999'
      expect(klazz.valid?).to be_falsey
    end

    context 'when phone already exists' do
      before { create(:customer, phone:) }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds phone_exists error' do
        klazz.valid?
        expect(klazz.errors[:phone]).to include('ya esta registrado')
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

    context 'when customer_id is not given' do
      it 'creates a new customer' do
        shipment.reload
        expect { klazz.update }.to change(Customer, :count).by(1)
      end

      it 'sets the shipment customer_name' do
        klazz.update
        expect(shipment.reload.customer_name).to eq(name)
      end

      it 'sets the shipment customer_phone' do
        klazz.update
        expect(shipment.reload.customer_phone).to eq(phone)
      end

      it 'sets the shipment customer_phone_code' do
        klazz.update
        expect(shipment.reload.customer_phone_code).to eq(phone_code)
      end

      it 'sets the shipment customer_address' do
        klazz.update
        expect(shipment.reload.customer_address).to eq(address)
      end

      it 'sets the shipment customer_notes' do
        klazz.update
        expect(shipment.reload.customer_notes).to eq(notes)
      end
    end

    context 'when customer_id is given' do
      let(:customer) { create(:customer, name: 'Existing Customer', phone: '5551234567', phone_code: '1') }
      let(:options) { { shipment:, customer_id: customer.id } }

      it 'does not create a new customer' do
        customer.reload
        shipment.reload
        expect { klazz.update }.not_to change(Customer, :count)
      end

      it 'sets the shipment customer_name from the existing customer' do
        klazz.update
        expect(shipment.reload.customer_name).to eq(customer.name)
      end

      it 'sets the shipment customer_phone from the existing customer' do
        klazz.update
        expect(shipment.reload.customer_phone).to eq(customer.phone)
      end

      it 'sets the shipment customer to the existing customer' do
        klazz.update
        expect(shipment.reload.customer).to eq(customer)
      end
    end

    context 'when address are not given for a new customer' do
      let(:address) { nil }

      it 'does not set the customer address' do
        klazz.update
        customer = klazz.shipment.customer
        expect(customer.address).to be_nil
      end
    end

    context 'when notes are not given for a new customer' do
      let(:notes) { nil }

      it 'does not set the customer notes' do
        klazz.update
        customer = klazz.shipment.customer
        expect(customer.notes).to be_nil
      end
    end
  end
end

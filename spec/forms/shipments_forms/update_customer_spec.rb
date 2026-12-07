require 'rails_helper'

RSpec.describe ShipmentsForms::UpdateCustomer, type: :form do
  let(:customer) { create(:customer, name: 'Old Name', phone: '5551234567', phone_code: '1') }
  let(:shipment) { create(:shipment, customer:) }
  let(:name) { 'Maria Perez' }
  let(:phone) { '1234567890' }
  let(:phone_code) { '521' }
  let(:address) { 'My new address updated' }
  let(:notes) { 'New Notes Updated' }
  let(:options) { { shipment:, customer:, name:, phone:, phone_code:, address:, notes: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:phone) }
    it { is_expected.to respond_to(:phone_code) }
    it { is_expected.to respond_to(:address) }
    it { is_expected.to respond_to(:notes) }
    it { is_expected.to respond_to(:customer) }
    it { is_expected.to respond_to(:shipment) }
  end

  describe 'validations' do
    it 'validates presence of customer' do
      klazz.customer = nil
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

    it 'validates presence of phone_code' do
      klazz.phone_code = nil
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

    it 'validates that phone_code is included in the allowed list' do
      klazz.phone_code = '+999'
      expect(klazz.valid?).to be_falsey
    end

    context 'when keeping the same phone as the current customer' do
      let(:phone) { customer.phone }

      it 'is valid' do
        expect(klazz.valid?).to be_truthy
      end
    end

    context 'when phone belongs to a different customer' do
      before { create(:customer, phone:) }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds phone_exists error' do
        klazz.valid?
        expect(klazz.errors[:phone]).to include('ya está registrado')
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

    it 'does not create a new customer' do
      shipment.reload
      expect { klazz.update }.not_to change(Customer, :count)
    end

    it 'updates the name of the customer' do
      expect { klazz.update }.to change { customer.reload.name }.to(name)
    end

    it 'updates the phone of the customer' do
      expect { klazz.update }.to change { customer.reload.phone }.to(phone)
    end

    it 'updates the phone_code of the customer' do
      expect { klazz.update }.to change { customer.reload.phone_code }.to(phone_code)
    end

    it 'updates the address of the customer' do
      expect { klazz.update }.to change { customer.reload.address }.to(address)
    end

    it 'updates the notes of the customer' do
      expect { klazz.update }.to change { customer.reload.notes }.to(notes)
    end

    it 'keeps the shipment associated to the same customer' do
      klazz.update
      expect(shipment.reload.customer).to eq(customer)
    end

    it 'updates the shipment customer_name' do
      klazz.update
      expect(shipment.reload.customer_name).to eq(name)
    end

    it 'updates the shipment customer_phone' do
      klazz.update
      expect(shipment.reload.customer_phone).to eq(phone)
    end

    it 'updates the shipment customer_phone_code' do
      klazz.update
      expect(shipment.reload.customer_phone_code).to eq(phone_code)
    end

    it 'updates the shipment customer_address' do
      klazz.update
      expect(shipment.reload.customer_address).to eq(address)
    end

    it 'updates the shipment customer_notes' do
      klazz.update
      expect(shipment.reload.customer_notes).to eq(notes)
    end
  end
end

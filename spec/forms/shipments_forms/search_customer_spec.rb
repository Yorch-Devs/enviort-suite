require 'rails_helper'

RSpec.describe ShipmentsForms::SearchCustomer, type: :form do
  let(:name)  { 'Maria Perez' }
  let(:phone) { '1234567890' }
  let(:options) { { name:, phone: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:phone) }
  end

  describe 'validations' do
    it 'is valid without name or phone' do
      klazz.name = nil
      klazz.phone = nil
      expect(klazz.valid?).to be_truthy
    end

    it 'validates the maximum length of name' do
      klazz.name = 'a' * 26
      expect(klazz.valid?).to be_falsey
    end

    it 'is valid when name is within the maximum length' do
      klazz.name = 'a' * 25
      expect(klazz.valid?).to be_truthy
    end

    it 'validates the maximum length of phone' do
      klazz.phone = '12345678901'
      expect(klazz.valid?).to be_falsey
    end

    it 'is valid when phone is within the maximum length' do
      klazz.phone = '1234567890'
      expect(klazz.valid?).to be_truthy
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
  end
end

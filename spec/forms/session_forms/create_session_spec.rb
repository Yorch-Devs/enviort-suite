require 'rails_helper'

RSpec.describe SessionForms::CreateSession, type: :form do
  let(:password) { 'password123' }
  let(:user) { create(:user, password:, password_confirmation: password) }
  let(:email) { user.email }
  let(:options) { { email:, password: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:email) }
    it { is_expected.to respond_to(:password) }
    it { is_expected.to respond_to(:user_id) }
  end

  describe 'validations' do
    it 'validates presence of email' do
      klazz.email = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of password' do
      klazz.password = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if user does not exist' do
      klazz.email = 'non_existent@example.com'
      expect(klazz.valid?).to be_falsey
    end

    it 'adds email_does_not_exist error if user does not exist' do
      klazz.email = 'non_existent@example.com'
      klazz.valid?
      expect(klazz.errors[:email]).to include('no existe')
    end

    it 'validates if password is invalid' do
      klazz.password = 'wrong_password'
      expect(klazz.valid?).to be_falsey
    end

    it 'adds invalid_password error if password is invalid' do
      klazz.password = 'wrong_password'
      klazz.valid?
      expect(klazz.errors[:password]).to include('es invalida')
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.email = nil
      expect(klazz.save).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.save).to be_truthy
    end

    it 'sets the user_id' do
      expect { klazz.save }.to change { klazz.user_id }.from(nil).to(user.id)
    end
  end
end

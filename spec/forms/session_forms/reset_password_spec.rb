require 'rails_helper'

RSpec.describe SessionForms::ResetPassword, type: :form do
  let(:user) { create(:user) }
  let(:reset_password_token) { 'a_valid_token' }
  let(:password) { 'new_password123' }
  let(:password_confirmation) { 'new_password123' }
  let(:options) { { reset_password_token:, password:, password_confirmation:, user: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:reset_password_token) }
    it { is_expected.to respond_to(:password) }
    it { is_expected.to respond_to(:password_confirmation) }
    it { is_expected.to respond_to(:user) }
  end

  describe 'validations' do
    it 'validates presence of reset_password_token' do
      klazz.reset_password_token = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of password' do
      klazz.password = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of password_confirmation' do
      klazz.password_confirmation = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of user' do
      klazz.user = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates minimum length of password' do
      klazz.password = '123'
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if passwords do not match' do
      klazz.password_confirmation = 'different_password'
      expect(klazz.valid?).to be_falsey
    end

    it 'adds passwords_does_not_match error if passwords do not match' do
      klazz.password_confirmation = 'different_password'
      klazz.valid?
      expect(klazz.errors.of_kind?(:password_confirmation, :passwords_does_not_match)).to be_truthy
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.password = nil
      expect(klazz.save).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.save).to be_truthy
    end

    it 'resets the password of the user' do
      expect(user).to receive(:reset_password).with(password, password_confirmation)
      klazz.save
    end
  end
end

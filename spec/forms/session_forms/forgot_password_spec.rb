require 'rails_helper'

RSpec.describe SessionForms::ForgotPassword, type: :form do
  let(:user) { create(:user) }
  let(:email) { user.email }
  let(:options) { { email: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:email) }
  end

  describe 'validations' do
    it 'validates presence of email' do
      klazz.email = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if user does not exist' do
      klazz.email = 'non_existent@example.com'
      expect(klazz.valid?).to be_falsey
    end

    it 'adds email_does_not_exist error if user does not exist' do
      klazz.email = 'non_existent@example.com'
      klazz.valid?
      expect(klazz.errors.of_kind?(:email, :email_does_not_exist)).to be_truthy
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
  end
end

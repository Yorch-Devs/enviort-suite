require 'rails_helper'

RSpec.describe Expense, type: :model do
  subject(:expense) { create(:expense) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:amount) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:trip) }
  end
end

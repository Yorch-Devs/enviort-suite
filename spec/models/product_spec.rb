require 'rails_helper'

RSpec.describe Product, type: :model do
  subject(:product) { create(:product) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:price) }
    it { is_expected.to validate_numericality_of(:price).is_greater_than(0) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:packages) }
  end
end

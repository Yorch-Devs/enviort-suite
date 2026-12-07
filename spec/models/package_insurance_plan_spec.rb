require 'rails_helper'

RSpec.describe PackageInsurancePlan, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:packages) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:cost) }
    it { is_expected.to validate_presence_of(:coverage) }
  end
end

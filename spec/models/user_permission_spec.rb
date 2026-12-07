require 'rails_helper'

RSpec.describe UserPermission, type: :model do
  subject(:user_permission) { create(:user_permission) }

  describe 'validations' do
    it { is_expected.to validate_inclusion_of(:name).in_array(ALL_PERMISSIONS) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end
end

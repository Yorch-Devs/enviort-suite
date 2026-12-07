require 'rails_helper'

RSpec.describe UsersQueries::LoadNonSystemUsers, type: :query do
  describe '.call' do
    let!(:employee_user) { create(:user, :as_employee, name: 'Bruno') }
    let!(:owner_user) { create(:user, name: 'Ana') }
    let!(:system_user) { create(:user, :as_system, name: 'Sistema') }

    it 'returns only non-system users' do
      expect(described_class.call).to contain_exactly(employee_user, owner_user)
    end

    it 'does not include system users' do
      expect(described_class.call).not_to include(system_user)
    end

    it 'orders users by name ascending' do
      expect(described_class.call).to eq([owner_user, employee_user])
    end
  end
end

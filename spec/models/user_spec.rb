require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { create(:user) }

  describe 'associations' do
    it { is_expected.to have_many(:user_permissions).dependent(:destroy) }
    it { is_expected.to have_many(:shipments).dependent(:destroy) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:role).with_values(ALL_USER_ROLES) }
  end

  describe '#can?' do
    context 'when the user has the permission' do
      it 'returns true' do
        expect(user.can?(TRIPS_READ)).to be_truthy
      end
    end

    context 'when the user does not have the permission' do
      before { user.user_permissions.destroy_all }

      it 'returns false' do
        expect(user.reload.can?(TRIPS_READ)).to be_falsey
      end
    end
  end

  describe '#permissions' do
    it 'returns the names of all user_permissions' do
      expect(user.permissions).to contain_exactly(*ALL_PERMISSIONS)
    end

    context 'when the user has no permissions' do
      before { user.user_permissions.destroy_all }

      it 'returns an empty array' do
        expect(user.reload.permissions).to eq([])
      end
    end
  end

  describe '#no_shipments_registered?' do
    context 'when there are no registered shipments' do
      it 'returns true' do
        expect(user.no_shipments_registered?).to be_truthy
      end
    end

    context 'when there is at least one registered shipment' do
      let!(:shipment) { create(:shipment, user:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }

      it 'returns false' do
        expect(user.no_shipments_registered?).to be_falsey
      end
    end
  end

  describe '#total_shipments_registered_count' do
    context 'when there are no registered shipments' do
      it 'returns 0' do
        expect(user.total_shipments_registered_count).to eq(0)
      end
    end

    context 'when there are registered shipments' do
      let(:user) { create(:user) }
      let(:trip) { create(:trip) }
      let(:customer) { create(:customer) }
      let!(:registered_shipment) { create(:shipment, user:, trip:, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
      let!(:draft_shipment) { create(:shipment, user:, trip:, customer:, status: SHIPMENT_DRAFT_STATUS) }

      it 'returns only the count of registered shipments' do
        expect(user.total_shipments_registered_count).to eq(1)
      end
    end
  end

  describe '#total_permissions_counter' do
    it 'returns the count of the user permissions' do
      expect(user.total_permissions_counter).to eq(user.permissions.size)
    end

    it 'returns the count of ALL_PERMISSIONS given the factory seeds all of them' do
      expect(user.total_permissions_counter).to eq(ALL_PERMISSIONS.size)
    end

    context 'when the user has no permissions' do
      before { user.user_permissions.destroy_all }

      it 'returns 0' do
        expect(user.reload.total_permissions_counter).to eq(0)
      end
    end
  end
end

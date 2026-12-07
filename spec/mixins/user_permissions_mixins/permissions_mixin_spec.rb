require 'rails_helper'

RSpec.describe UserPermissionsMixins::PermissionsMixin do
  describe 'constants' do
    it 'includes all 9 permissions in ALL_PERMISSIONS' do
      expect(ALL_PERMISSIONS.size).to eq(9)
    end

    it 'every permission in OPERATIONS_PERMISSIONS is included in ALL_PERMISSIONS' do
      expect(ALL_PERMISSIONS).to include(*OPERATIONS_PERMISSIONS)
    end

    it 'every permission in CATALOG_PERMISSIONS is included in ALL_PERMISSIONS' do
      expect(ALL_PERMISSIONS).to include(*CATALOG_PERMISSIONS)
    end

    it 'every permission in FINANCE_PERMISSIONS is included in ALL_PERMISSIONS' do
      expect(ALL_PERMISSIONS).to include(*FINANCE_PERMISSIONS)
    end

    it 'OPERATIONS_PERMISSIONS, CATALOG_PERMISSIONS and FINANCE_PERMISSIONS together account for all permissions without duplicates' do
      combined = OPERATIONS_PERMISSIONS + CATALOG_PERMISSIONS + FINANCE_PERMISSIONS
      expect(combined).to match_array(ALL_PERMISSIONS)
    end

    it 'freezes ALL_PERMISSIONS' do
      expect(ALL_PERMISSIONS).to be_frozen
    end
  end
end

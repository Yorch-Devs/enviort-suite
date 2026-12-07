require 'rails_helper'

RSpec.describe UsersMixins::RolesMixin do
  describe 'constants' do
    it 'includes all roles in ALL_USER_ROLES, in order' do
      expect(ALL_USER_ROLES).to eq(
        [USER_SYSTEM_ROLE, USER_OWNER_ROLE, USER_EMPLOYEE_ROLE]
      )
    end

    it 'freezes ALL_USER_ROLES' do
      expect(ALL_USER_ROLES).to be_frozen
    end
  end
end

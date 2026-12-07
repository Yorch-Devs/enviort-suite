require 'rails_helper'

RSpec.describe AppDataServices::SeedUserPermissions do
  let(:system_email) { 'system@example.com' }
  let(:owner1_email) { 'owner1@example.com' }
  let(:owner2_email) { 'owner2@example.com' }
  let(:system_data) { [{ name: 'Jorge Ortiz', email: system_email }] }
  let(:owner_data) do
    [
      { name: 'Owner One', email: owner1_email },
      { name: 'Owner Two', email: owner2_email }
    ]
  end

  before do
    allow(Rails.application.credentials).to receive(:dig).with(:app, :users, :system).and_return(system_data)
    allow(Rails.application.credentials).to receive(:dig).with(:app, :users, :owners).and_return(owner_data)
  end

  describe '#call' do
    context 'when no users exist yet' do
      it 'does nothing and does not raise an error' do
        expect { described_class.call }.not_to raise_error
      end

      it 'does not touch the credentials at all' do
        described_class.call
        expect(Rails.application.credentials).not_to have_received(:dig)
      end
    end

    context 'when users exist' do
      let(:other_email) { 'someone-else@example.com' }
      let!(:system_user) { create(:user, email: system_email) }
      let!(:owner_user)  { create(:user, email: owner1_email) }
      let!(:other_user)  { create(:user, email: other_email) }

      before do
        UserPermission.destroy_all
      end

      it 'creates a user_permission for every permission for the system user' do
        described_class.call
        expect(system_user.user_permissions.pluck(:name)).to match_array(ALL_PERMISSIONS)
      end

      it 'creates a user_permission for every permission for the owner user' do
        described_class.call
        expect(owner_user.user_permissions.pluck(:name)).to match_array(ALL_PERMISSIONS)
      end

      it 'does not create permissions for users outside the system/owner emails' do
        described_class.call
        expect(other_user.user_permissions).to be_empty
      end

      it 'skips emails that do not match any existing user' do
        allow(Rails.application.credentials)
          .to receive(:dig).with(:app, :users, :system)
          .and_return([{ name: 'Missing', email: 'missing@example.com' }])

        expect { described_class.call }.not_to raise_error
      end
    end

    context 'when a user already has permissions assigned' do
      let!(:system_user) { create(:user, email: system_email) }

      before do
        system_user.user_permissions.destroy_all
        system_user.user_permissions.create(name: ALL_PERMISSIONS.first)
      end

      it 'replaces the existing permissions instead of duplicating them' do
        described_class.call
        expect(system_user.reload.user_permissions.pluck(:name)).to match_array(ALL_PERMISSIONS)
      end

      it 'does not leave duplicate entries when called more than once' do
        described_class.call
        described_class.call
        expect(system_user.reload.user_permissions.count).to eq(ALL_PERMISSIONS.size)
      end
    end
  end
end

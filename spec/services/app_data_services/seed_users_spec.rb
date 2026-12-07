require 'rails_helper'

RSpec.describe AppDataServices::SeedUsers do
  let(:system_data) { [{ name: 'Jorge Ortiz', email: 'system@example.com' }] }
  let(:owners_data) do
    [
      { name: 'Owner One', email: 'owner1@example.com' },
      { name: 'Owner Two', email: 'owner2@example.com' }
    ]
  end

  before do
    allow(Rails.application.credentials).to receive(:dig).with(:app, :users, :system).and_return(system_data)
    allow(Rails.application.credentials).to receive(:dig).with(:app, :users, :owners).and_return(owners_data)
  end

  describe '#call' do
    context 'when no users exist yet' do
      it 'creates a user for each system entry' do
        described_class.call
        expect(User.find_by(email: 'system@example.com')).to be_present
      end

      it 'creates a user for each owner entry' do
        described_class.call
        expect(User.find_by(email: 'owner1@example.com')).to be_present
        expect(User.find_by(email: 'owner2@example.com')).to be_present
      end

      it 'assigns the system role to system users' do
        described_class.call
        user = User.find_by(email: 'system@example.com')
        expect(user.role).to eq(USER_SYSTEM_ROLE)
      end

      it 'assigns the owner role to owner users' do
        described_class.call
        user = User.find_by(email: 'owner1@example.com')
        expect(user.role).to eq(USER_OWNER_ROLE)
      end

      it 'assigns the correct name to each created user' do
        described_class.call
        user = User.find_by(email: 'system@example.com')
        expect(user.name).to eq('Jorge Ortiz')
      end

      it 'creates the expected total number of users' do
        expect { described_class.call }.to change(User, :count).by(system_data.size + owners_data.size)
      end
    end

    context 'when at least one user already exists' do
      before { create(:user) }

      it 'does not create any additional user' do
        expect { described_class.call }.not_to change(User, :count)
      end

      it 'does not attempt to read credentials at all' do
        described_class.call
        expect(Rails.application.credentials).not_to have_received(:dig)
      end
    end
  end

  describe '#seed_system_users' do
    it 'creates users with the system role from credentials' do
      described_class.seed_system_users
      user = User.find_by(email: 'system@example.com')

      expect(user).to be_present
      expect(user.role).to eq(USER_SYSTEM_ROLE)
    end
  end

  describe '#seed_owner_users' do
    it 'creates users with the owner role from credentials' do
      described_class.seed_owner_users
      user = User.find_by(email: 'owner1@example.com')

      expect(user).to be_present
      expect(user.role).to eq(USER_OWNER_ROLE)
    end
  end

  describe '#create_users' do
    it 'skips creating the user if the email already exists' do
      create(:user, email: 'system@example.com')

      expect do
        described_class.create_users([{ name: 'Jorge Ortiz', email: 'system@example.com' }], USER_SYSTEM_ROLE)
      end.not_to change(User, :count)
    end

    it 'creates a new user with the given role when the email does not exist' do
      described_class.create_users([{ name: 'New User', email: 'new@example.com' }], USER_OWNER_ROLE)
      user = User.find_by(email: 'new@example.com')

      expect(user).to be_present
      expect(user.role).to eq(USER_OWNER_ROLE)
      expect(user.name).to eq('New User')
    end

    it 'creates a user for each entry in the given array' do
      users_data = [
        { name: 'User A', email: 'user_a@example.com' },
        { name: 'User B', email: 'user_b@example.com' }
      ]

      expect { described_class.create_users(users_data, USER_EMPLOYEE_ROLE) }.to change(User, :count).by(2)
    end
  end
end

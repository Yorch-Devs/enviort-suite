require 'rails_helper'

RSpec.describe AppDataServices::SeedData do
  describe '#call' do
    context 'when running in the test environment' do
      it 'does not seed anything' do
        expect(AppDataServices::SeedUsers).not_to receive(:call)
        expect(AppDataServices::SeedUserPermissions).not_to receive(:call)

        described_class.call
      end
    end

    context 'when not running in the test environment' do
      before do
        allow(Rails.env).to receive(:test?).and_return(false)
      end

      it 'seeds the users' do
        expect(AppDataServices::SeedUsers).to receive(:call)
        allow(AppDataServices::SeedUserPermissions).to receive(:call)

        described_class.call
      end

      it 'seeds the user permissions' do
        allow(AppDataServices::SeedUsers).to receive(:call)
        expect(AppDataServices::SeedUserPermissions).to receive(:call)

        described_class.call
      end

      it 'seeds users before seeding permissions' do
        call_order = []

        allow(AppDataServices::SeedUsers).to receive(:call) { call_order << :users }
        allow(AppDataServices::SeedUserPermissions).to receive(:call) { call_order << :permissions }

        described_class.call

        expect(call_order).to eq(%i[users permissions])
      end

      it 'seeds the package insurance plans' do
        allow(AppDataServices::SeedUsers).to receive(:call)
        allow(AppDataServices::SeedUserPermissions).to receive(:call)
        expect(AppDataServices::SeedPackageInsurancePlans).to receive(:call)

        described_class.call
      end
    end
  end
end

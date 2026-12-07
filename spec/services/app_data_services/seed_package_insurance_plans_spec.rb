require 'rails_helper'

RSpec.describe AppDataServices::SeedPackageInsurancePlans do
  before { allow(described_class).to receive(:puts) }

  describe '.call' do
    it 'creates the 10 insurance plans' do
      expect { described_class.call }.to change(PackageInsurancePlan, :count).by(10)
    end

    it 'creates the plans from 20 to 200 USD with 5 times its coverage' do
      described_class.call

      plans = PackageInsurancePlan.order(:cost).pluck(:cost, :coverage)
      expect(plans.first).to eq([20, 100])
      expect(plans.last).to eq([200, 1000])
      expect(plans).to all(satisfy { |cost, coverage| coverage == cost * 5 })
    end

    it 'does not duplicate the plans when it runs again' do
      described_class.call

      expect { described_class.call }.not_to change(PackageInsurancePlan, :count)
    end
  end
end

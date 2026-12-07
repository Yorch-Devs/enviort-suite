require 'rails_helper'

RSpec.describe PackageInsurancePlanHelper, type: :helper do
  describe '#package_insurance_plan_select_options' do
    let!(:expensive_plan) { create(:package_insurance_plan, cost: 40, coverage: 200) }
    let!(:cheap_plan)     { create(:package_insurance_plan, cost: 20, coverage: 100) }

    it 'returns the plans ordered by cost' do
      ids = helper.package_insurance_plan_select_options.map(&:last)
      expect(ids).to eq([cheap_plan.id, expensive_plan.id])
    end

    it 'builds a label with the cost and the coverage' do
      label = helper.package_insurance_plan_select_options.first.first
      expect(label).to eq('$20.00 USD (cubre hasta $100.00 USD)')
    end
  end
end

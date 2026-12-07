require 'rails_helper'

RSpec.describe PackagesForms::UpdatePackage, type: :form do
  let(:package) do
    create(
      :package,
      declaration: 'Original declaration',
      public_notes: 'Original public notes',
      price: 350
    )
  end
  let(:product) { create(:product) }
  let(:product_id) { product.id.to_s }
  let(:declaration) { 'Customer declaration' }
  let(:public_notes) { 'Public notes test' }
  let(:price) { 500 }
  let(:options) { { product_id:, package:, price:, declaration:, public_notes: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:price) }
    it { is_expected.to respond_to(:declaration) }
    it { is_expected.to respond_to(:public_notes) }
    it { is_expected.to respond_to(:product_id) }
    it { is_expected.to respond_to(:package_insurance_plan_id) }
    it { is_expected.to respond_to(:package) }
  end

  describe 'validations' do
    it 'validates presence of product_id' do
      klazz.product_id = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of package' do
      klazz.package = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if product does not exist' do
      klazz.product_id = 'non_existent_id'
      expect(klazz.valid?).to be_falsey
    end

    it 'adds does not exist error if product does not exist' do
      klazz.product_id = 'non_existent_id'
      klazz.valid?
      expect(klazz.errors[:product]).to include('no existe')
    end

    it 'adds does not exist error if insurance plan does not exist' do
      klazz.package_insurance_plan_id = SecureRandom.uuid
      klazz.valid?
      expect(klazz.errors.of_kind?(:package_insurance_plan, :package_insurance_plan_does_not_exist)).to be_truthy
    end
  end

  describe '#update' do
    it 'returns false if invalid' do
      klazz.product_id = nil
      expect(klazz.update).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.update).to be_truthy
    end

    it 'updates the package product' do
      expect { klazz.update }.to change { package.reload.product }.to(product)
    end

    it 'updates the package price to the given price' do
      expect { klazz.update }.to change { package.reload.price.to_i }.to(price)
    end

    it 'updates the package declaration when declaration are given' do
      expect { klazz.update }.to change { package.reload.declaration }.to(declaration)
    end

    it 'updates the package public_notes when public_notes are given' do
      expect { klazz.update }.to change { package.reload.public_notes }.to(public_notes)
    end

    context 'when declaration is not given' do
      it 'changes the package declaration' do
        expect(package.declaration).to be_present
        klazz.declaration = nil
        klazz.update
        expect(package.declaration).to be_nil
      end
    end

    context 'when public_notes is not given' do
      it 'changes the package public_notes' do
        expect(package.public_notes).to be_present
        klazz.public_notes = nil
        klazz.update
        expect(package.public_notes).to be_nil
      end
    end

    describe 'insurance plan' do
      let(:plan) { create(:package_insurance_plan, cost: 40, coverage: 200) }

      context 'when a plan is selected' do
        before { klazz.package_insurance_plan_id = plan.id }

        it 'assigns the plan and copies its cost and coverage' do
          klazz.update
          package.reload

          expect(package.package_insurance_plan).to eq(plan)
          expect(package.insurance_cost).to eq(40)
          expect(package.insurance_coverage).to eq(200)
        end

        it 'keeps the copied values when the plan changes later' do
          klazz.update
          plan.update!(cost: 999, coverage: 9999)

          expect(package.reload.insurance_cost).to eq(40)
          expect(package.reload.insurance_coverage).to eq(200)
        end
      end

      context 'when no plan is selected' do
        it 'updates the package without failing' do
          expect(klazz.update).to be_truthy
          expect(package.reload.insurance_cost).to eq(0)
        end
      end

      context 'when the package had insurance and it is removed' do
        before do
          package.update!(package_insurance_plan: plan, insurance_cost: 40, insurance_coverage: 200)
          klazz.package_insurance_plan_id = ''
        end

        it 'removes the plan and resets the insurance values' do
          klazz.update
          package.reload

          expect(package.package_insurance_plan).to be_nil
          expect(package.insurance_cost).to eq(0)
          expect(package.insurance_coverage).to eq(0)
        end
      end

      context 'when the plan does not exist' do
        before { klazz.package_insurance_plan_id = 'non_existent_id' }

        it 'is invalid' do
          expect(klazz.valid?).to be_falsey
          expect(klazz.errors.of_kind?(:package_insurance_plan, :package_insurance_plan_does_not_exist)).to be_truthy
        end
      end
    end
  end
end

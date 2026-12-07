require 'rails_helper'

RSpec.describe PackagesForms::CreatePackage, type: :form do
  let(:shipment) { create(:shipment) }
  let(:product)  { create(:product) }
  let(:product_id) { product.id.to_s }
  let(:public_notes) { 'Public notes test' }
  let(:declaration) { 'Customer declaration' }
  let(:price) { 100 }
  let(:options) { { product_id:, shipment:, price:, declaration:, public_notes: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:price) }
    it { is_expected.to respond_to(:public_notes) }
    it { is_expected.to respond_to(:declaration) }
    it { is_expected.to respond_to(:product_id) }
    it { is_expected.to respond_to(:package_insurance_plan_id) }
    it { is_expected.to respond_to(:shipment) }
    it { is_expected.to respond_to(:package) }
  end

  describe 'validations' do
    it 'validates presence of product_id' do
      klazz.product_id = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of shipment' do
      klazz.shipment = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if price is less than or equal to 0' do
      klazz.price = 0
      expect(klazz.valid?).to be_falsey
    end

    it 'validates if product does not exist' do
      klazz.product_id = 'non_existent_id'
      expect(klazz.valid?).to be_falsey
    end

    it 'adds product_does_not_exist error if product does not exist' do
      klazz.product_id = 'non_existent_id'
      klazz.valid?
      expect(klazz.errors.of_kind?(:product, :product_does_not_exist)).to be_truthy
    end

    it 'adds does not exist error if insurance plan does not exist' do
      klazz.package_insurance_plan_id = SecureRandom.uuid
      klazz.valid?
      expect(klazz.errors.of_kind?(:package_insurance_plan, :package_insurance_plan_does_not_exist)).to be_truthy
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.product_id = nil
      expect(klazz.save).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.save).to be_truthy
    end

    it 'creates a new package' do
      expect { klazz.save }.to change { shipment.packages.count }.by(1)
    end

    it 'sets the package name from the product' do
      klazz.save
      expect(klazz.package.name).to eq(product.name)
    end

    it 'sets the package price to the given price' do
      klazz.save
      expect(klazz.package.price).to eq(price)
    end

    it 'sets the package declaration' do
      klazz.save
      expect(klazz.package.declaration).to eq(declaration)
    end

    it 'sets the package public_notes' do
      klazz.save
      expect(klazz.package.public_notes).to eq(public_notes)
    end

    context 'when declaration is not given' do
      let(:declaration) { nil }

      it 'does not set the package declaration' do
        klazz.save
        expect(klazz.package.declaration).to be_nil
      end
    end

    context 'when public_notes is not given' do
      let(:public_notes) { nil }

      it 'does not set the package public_notes' do
        klazz.save
        expect(klazz.package.public_notes).to be_nil
      end
    end

    describe 'insurance plan' do
      let(:plan) { create(:package_insurance_plan, cost: 20, coverage: 100) }

      context 'when a plan is selected' do
        before { klazz.package_insurance_plan_id = plan.id }

        it 'assigns the plan and copies its cost and coverage' do
          klazz.save
          package = klazz.package.reload

          expect(package.package_insurance_plan).to eq(plan)
          expect(package.insurance_cost).to eq(20)
          expect(package.insurance_coverage).to eq(100)
          expect(package.total_price).to eq(price + 20)
        end
      end

      context 'when no plan is selected' do
        it 'creates the package without insurance' do
          klazz.save
          package = klazz.package.reload

          expect(package.package_insurance_plan).to be_nil
          expect(package.insurance_cost).to eq(0)
        end
      end

      context 'when the select sends a blank plan' do
        before { klazz.package_insurance_plan_id = '' }

        it 'creates the package without insurance' do
          expect(klazz.save).to be_truthy
          expect(klazz.package.reload.package_insurance_plan).to be_nil
        end
      end

      context 'when the plan does not exist' do
        before { klazz.package_insurance_plan_id = 'non_existent_id' }

        it 'is invalid' do
          expect(klazz.valid?).to be_falsey
          expect(klazz.errors.of_kind?(:package_insurance_plan, :package_insurance_plan_does_not_exist)).to be_truthy
        end

        it 'does not create the package' do
          expect { klazz.save }.not_to change(Package, :count)
        end
      end
    end
  end
end

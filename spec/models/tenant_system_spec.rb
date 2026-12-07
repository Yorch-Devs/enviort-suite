require 'rails_helper'

RSpec.describe TenantSystem, type: :model do
  describe 'factory' do
    it 'is valid' do
      expect(build(:tenant_system)).to be_valid
    end
  end

  describe 'validations' do
    it { is_expected.to validate_numericality_of(:zone_fee).is_greater_than_or_equal_to(0).allow_nil }
    it { is_expected.to validate_numericality_of(:overweight_limit_lb).is_greater_than_or_equal_to(0).allow_nil }
    it { is_expected.to validate_numericality_of(:overweight_fee_per_lb).is_greater_than_or_equal_to(0).allow_nil }

    %i[zone_fee overweight_limit_lb overweight_fee_per_lb].each do |attribute|
      context "when #{attribute} is negative" do
        it 'is invalid' do
          tenant_system = build(:tenant_system, attribute => -1)

          expect(tenant_system).not_to be_valid
          expect(tenant_system.errors[attribute]).to be_present
        end
      end

      context "when #{attribute} is zero" do
        it 'is valid' do
          expect(build(:tenant_system, attribute => 0)).to be_valid
        end
      end

      context "when #{attribute} is nil" do
        it 'is valid' do
          expect(build(:tenant_system, attribute => nil)).to be_valid
        end
      end
    end
  end

  describe 'status enum' do
    it 'keeps the integer mapping stable' do
      expect(described_class.statuses).to eq(
        'active' => 0, 'payment_pending' => 1, 'suspended' => 2
      )
    end

    it 'defaults to active' do
      expect(described_class.new).to be_active
    end
  end

  describe '#status_formatted' do
    {
      TENANT_STATUS_ACTIVE => 'Activo',
      TENANT_PAYMENT_PENDING_STATUS => 'Pago pendiente',
      TENANT_SUSPENDED_STATUS => 'Suspendido'
    }.each do |status, label|
      it "returns #{label} for #{status}" do
        expect(described_class.new(status:).status_formatted).to eq(label)
      end
    end

    it 'returns the raw status when it is nil' do
      expect(described_class.new(status: nil).status_formatted).to be_nil
    end
  end

  describe '#accessible?' do
    it 'is true when the tenant is active' do
      expect(described_class.new(status: TENANT_STATUS_ACTIVE)).to be_accessible
    end

    it 'is true when the payment is pending' do
      expect(described_class.new(status: TENANT_PAYMENT_PENDING_STATUS)).to be_accessible
    end

    it 'is false when the tenant is suspended' do
      expect(described_class.new(status: TENANT_SUSPENDED_STATUS)).not_to be_accessible
    end

    it 'is false when the status is nil' do
      expect(described_class.new(status: nil)).not_to be_accessible
    end
  end
end

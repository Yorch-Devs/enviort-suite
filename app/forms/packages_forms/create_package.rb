module PackagesForms
  class CreatePackage < BaseForm
    attribute :price,                     :decimal
    attribute :public_notes,              :string
    attribute :declaration,               :string
    attribute :product_id,                :string
    attribute :package_insurance_plan_id, :string
    attribute :apply_zone_fee,            :boolean
    attribute :weight_lb,                 :decimal
    attribute :overweight_fee,            :decimal
    attribute :shipment
    attribute :package

    validates :product_id, :shipment, :price, presence: true
    validates :price, numericality: { greater_than: 0 }, if: -> { price.present? }
    validates :weight_lb, numericality: { greater_than_or_equal_to: 0 }, if: -> { weight_lb.present? }
    validates :overweight_fee, numericality: { greater_than_or_equal_to: 0 }, if: -> { overweight_fee.present? }
    validate :product_present?, if: -> { product_id.present? }
    validate :package_insurance_plan_present?, if: -> { package_insurance_plan_id.present? }

    def save
      valid? ? perform : false
    end

    private

    def perform
      package                         = shipment.packages.new
      package.product                 = product
      package.name                    = product[:name]
      package.price                   = price
      package.weight_lb               = weight_lb if weight_lb.present?
      package.overweight_fee          = overweight_fee if overweight_fee.present?
      package.public_notes            = public_notes if public_notes.present?
      package.declaration             = declaration if declaration.present?
      package.package_insurance_plan  = package_insurance_plan if package_insurance_plan.present?
      package.insurance_cost          = package_insurance_plan.cost if package_insurance_plan.present?
      package.insurance_coverage      = package_insurance_plan.coverage if package_insurance_plan.present?
      package.zone_fee                = apply_zone_fee ? tenant_system_zone_fee : 0

      if package.save
        PackagesJobs::QrcodeGeneratorJob.perform_later(shipment.id, package.id)
        self.package = package
      else
        false
      end
    end

    def product_present?
      return if product.present?

      errors.add(:product, :product_does_not_exist)
    end

    def package_insurance_plan_present?
      return if package_insurance_plan.present?

      errors.add(:package_insurance_plan, :package_insurance_plan_does_not_exist)
    end

    def product
      @product ||= Product.find(product_id)
    rescue ActiveRecord::RecordNotFound
      false
    end

    def package_insurance_plan
      @package_insurance_plan ||= PackageInsurancePlan.find(package_insurance_plan_id)
    rescue ActiveRecord::RecordNotFound
      false
    end

    def tenant_system_zone_fee
      TenantSystem.first&.zone_fee || 0
    end
  end
end

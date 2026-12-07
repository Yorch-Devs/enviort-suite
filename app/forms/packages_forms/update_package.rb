module PackagesForms
  class UpdatePackage < BaseForm
    attribute :price,                     :decimal
    attribute :public_notes,              :string
    attribute :declaration,               :string
    attribute :product_id,                :string
    attribute :package_insurance_plan_id, :string
    attribute :apply_zone_fee,            :boolean
    attribute :weight_lb,                 :decimal
    attribute :overweight_fee,            :decimal
    attribute :package

    validates :product_id, :package, :price, presence: true
    validates :price, numericality: { greater_than: 0 }, if: -> { price.present? }
    validates :weight_lb, numericality: { greater_than_or_equal_to: 0 }, if: -> { weight_lb.present? }
    validates :overweight_fee, numericality: { greater_than_or_equal_to: 0 }, if: -> { overweight_fee.present? }
    validate :product_present?, if: -> { product_id.present? }
    validate :package_insurance_plan_present?, if: -> { package_insurance_plan_id.present? }

    def update
      valid? ? perform : false
    end

    private

    def perform
      package.name                    = product[:name]
      package.price                   = price
      package.weight_lb               = weight_lb
      package.overweight_fee          = overweight_fee || 0
      package.public_notes            = public_notes
      package.declaration             = declaration
      package.product                 = product
      package.package_insurance_plan  = package_insurance_plan.presence
      package.insurance_cost          = package_insurance_plan.presence&.cost || 0
      package.insurance_coverage      = package_insurance_plan.presence&.coverage || 0
      package.zone_fee                = apply_zone_fee ? tenant_system_zone_fee : 0
      package.save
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

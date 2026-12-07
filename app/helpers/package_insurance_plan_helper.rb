module PackageInsurancePlanHelper
  def package_insurance_plan_select_options
    PackageInsurancePlan.order(:cost).map do |plan|
      label = "#{number_to_currency(plan.cost)} USD (cubre hasta #{number_to_currency(plan.coverage)} USD)"
      [label, plan.id]
    end
  end
end

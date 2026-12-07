module AppDataServices
  class SeedPackageInsurancePlans
    class << self
      def call
        return if PackageInsurancePlan.exists?

        puts 'Seeding package insurance plans...'
        package_insurance_plan_data.each do |plan|
          PackageInsurancePlan.create!(plan)
        end
        puts 'Finished seeding package insurance plans.'
      end

      private

      def package_insurance_plan_data
        [
          { cost: 20, coverage: 100 },
          { cost: 40, coverage: 200 },
          { cost: 60, coverage: 300 },
          { cost: 80, coverage: 400 },
          { cost: 100, coverage: 500 },
          { cost: 120, coverage: 600 },
          { cost: 140, coverage: 700 },
          { cost: 160, coverage: 800 },
          { cost: 180, coverage: 900 },
          { cost: 200, coverage: 1000 }
        ]
      end
    end
  end
end

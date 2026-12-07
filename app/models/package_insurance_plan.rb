class PackageInsurancePlan < ApplicationRecord
  validates :cost, :coverage, presence: true

  has_many :packages
end

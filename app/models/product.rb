class Product < ApplicationRecord
  validates :name, :price, presence: true
  validates :price, numericality: true, if: :price
  validates :price, numericality: { greater_than: 0 }, if: :price

  has_many :packages
end

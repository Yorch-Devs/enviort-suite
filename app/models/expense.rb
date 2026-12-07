class Expense < ApplicationRecord
  belongs_to :trip

  validates :title, :amount, presence: true
end

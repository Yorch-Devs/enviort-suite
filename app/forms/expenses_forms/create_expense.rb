module ExpensesForms
  class CreateExpense < BaseForm
    MINIMUM_AMOUNT_ALLOWED = 0

    attribute :title,   :string
    attribute :amount,  :decimal
    attribute :trip
    attribute :expense

    validates :trip, :title, :amount, presence: true
    validates :amount, comparison: { greater_than: MINIMUM_AMOUNT_ALLOWED }, if: -> { amount.present? }

    def save
      valid? ? perform : false
    end

    private

    def perform
      self.expense = trip.expenses.create(title:, amount:)
    end
  end
end

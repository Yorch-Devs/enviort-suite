module ExpensesForms
  class UpdateExpense < BaseForm
    MINIMUM_AMOUNT_ALLOWED = 0

    attribute :title,   :string
    attribute :amount,  :decimal
    attribute :trip
    attribute :expense

    validates :trip, :title, :amount, presence: true
    validates :amount, comparison: { greater_than: MINIMUM_AMOUNT_ALLOWED }, if: -> { amount.present? }

    def update
      valid? ? perform : false
    end

    private

    def perform
      expense.update(title:, amount:)
    end
  end
end

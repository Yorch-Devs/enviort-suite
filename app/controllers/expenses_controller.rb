class ExpensesController < AuthenticatedController
  before_action :authorize_user
  before_action :expense, only: %i[destroy edit update]

  def index
    @trips = Trip.all.order(date: :desc)
  end

  def create
    create_expense_form = ExpensesForms::CreateExpense.new(create_expense_form_params)

    respond_to do |format|
      if create_expense_form.save
        format.html { redirect_to expenses_trip_path(trip) }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'new-expense-form',
            partial: 'expenses/form',
            locals: { model: create_expense_form, url: trip_expenses_path(trip), method: :post, id: 'new-expense-form' }
          )
        end
      end
    end
  end

  def edit
    @update_expense_form = ExpensesForms::UpdateExpense.new(initial_update_params)
  end

  def update
    update_expense_form = ExpensesForms::UpdateExpense.new(update_expense_form_params)

    respond_to do |format|
      if update_expense_form.update
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("expense-#{expense.id}", partial: 'expenses/expense', locals: { expense: }),
            turbo_stream.update('expense-frame', '')
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'expense-form',
            partial: 'expenses/form',
            locals: { model: update_expense_form, url: trip_expense_path(trip), method: :patch, id: 'expense-form' }
          )
        end
      end
    end
  end

  def destroy
    expense.destroy

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove("expense-#{expense.id}") }
    end
  end

  def trip_expenses
    @expenses = trip.expenses.order(created_at: :desc)
    @create_expense_form = ExpensesForms::CreateExpense.new(initial_create_expense_params)
  end

  private

  def expense
    @expense ||= trip.expenses.find(params[:id])
  end

  def trip
    @trip ||= Trip.find(params[:trip_id])
  end

  def create_expense_form_params
    params
      .require(:expenses_forms_create_expense)
      .permit(:title, :amount)
      .merge({ trip: })
  end

  def update_expense_form_params
    params
      .require(:expenses_forms_update_expense)
      .permit(:title, :amount)
      .merge({ trip:, expense: })
  end

  def initial_update_params
    expense
      .slice(:title, :amount)
      .merge({ trip: })
  end

  def initial_create_expense_params
    { trip: }
  end

  def authorize_user
    return if current_user.can?(EXPENSES_READ)

    user_not_authorized
  end
end

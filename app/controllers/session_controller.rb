class SessionController < AuthenticatedController
  skip_before_action :authenticate_user, except: %i[logout]
  skip_before_action :tenant_active?
  before_action :user_authenticated?, except: %i[logout]

  layout 'empty'

  def login
    @create_session_form = SessionForms::CreateSession.new
  end

  def create
    @create_session_form = SessionForms::CreateSession.new(create_session_form_params)

    if @create_session_form.save
      session[:user_id] = @create_session_form.user_id
      redirect_to root_path
    else
      render :login, status: :unprocessable_entity
    end
  end

  def logout
    session[:user_id] = nil
    redirect_to login_path
  end

  def forgot_password
    @forgot_password_form = SessionForms::ForgotPassword.new
  end

  def forgot_password_update
    @forgot_password_form = SessionForms::ForgotPassword.new(forgot_password_params)

    if @forgot_password_form.save
      redirect_to root_path, notice: 'Las instrucciones de recuperación han sido enviadas'
    else
      render :forgot_password, status: :unprocessable_entity
    end
  end

  def reset_password
    return redirect_to login_path, alert: 'Este enlace no es valido' if user.nil?

    if user.reset_password_period_valid?
      @reset_password_form = SessionForms::ResetPassword.new(initial_reset_password_params)
    else
      redirect_to login_path, alert: 'Este enlace ha expirado'
    end
  end

  def reset_password_update
    @reset_password_form = SessionForms::ResetPassword.new(reset_password_params)

    if @reset_password_form.save
      redirect_to root_path, notice: 'Tu contraseña ha sido actualizada exitosamente'
    else
      render :reset_password, status: :unprocessable_entity
    end
  end

  private

  def create_session_form_params
    params
      .require(:session_forms_create_session)
      .permit(:email, :password)
  end

  def forgot_password_params
    params
      .require(:session_forms_forgot_password)
      .permit(:email)
  end

  def initial_reset_password_params
    params
      .permit(:reset_password_token)
      .merge({ user: })
  end

  def reset_password_params
    params
      .require(:session_forms_reset_password)
      .permit(:password, :password_confirmation)
      .merge({ reset_password_token: params[:reset_password_token], user: })
  end

  def user
    @user ||= User.with_reset_password_token(params[:reset_password_token])
  end
end

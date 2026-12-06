class Admin::SessionsController < Admin::ApplicationController
  allow_unauthenticated_access only: [ :new, :create ]

  def new
    redirect_to admin_top_path if authenticated_admin?
  end

  def create
    if admin = Admin.authenticate_by(params.permit(:email_address, :password))
      start_new_session_for admin
      redirect_to admin_top_path
    else
      redirect_to new_admin_session_path, alert: "メールアドレスまたはパスワードが正しくありません"
    end
  end

  def destroy
    terminate_session
    redirect_to new_admin_session_path
  end
end


class Admin::UsersController < Admin::ApplicationController

  def index
    @users = User.order(:id).page(params[:page]).per(10)
  end

  def show
    @user = User.find(params[:id])
  end  

  def destroy
    @user = User.find(params[:id])

    if @user.destroy
      redirect_to admin_users_path, notice: "会員を退会させました。"
    else
      redirect_to admin_user_path(@user), alert: "退会処理に失敗しました。"
    end
  end      

end

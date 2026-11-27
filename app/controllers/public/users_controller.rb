class Public::UsersController < Public::ApplicationController

  def index
    @users = User.where.not(id:Current.user.id)
                 .order(:username)
                 .page(params[:page])
                 .per(10)
  end

  def show
    @user = User.find(params[:id])
    @posts = @user.posts
                  .order(created_at: :desc)
                  .page(params[:page])
                  .per(3)
  end
end

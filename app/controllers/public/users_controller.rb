class Public::UsersController < Public::ApplicationController
  def index

  end

  def show
    @user = User.find(params[:id])
    @posts = @user.posts
                  .order(created_at: :desc)
                  .page(params[:page])
                  .per(3)
  end
end

class Public::MyPagesController < Public::ApplicationController


  def show

    @user = Current.user
    @posts = @user.posts
                  .order(created_at: :desc)
                  .page(params[:page])
                  .per(3)

  end                
end

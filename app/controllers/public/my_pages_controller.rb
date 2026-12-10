class Public::MyPagesController < Public::ApplicationController
  before_action :ensure_guest_user, only: [:edit, :update]

  def show
    @user = Current.user
    @posts = @user.posts
                  .order(created_at: :desc)
                  .page(params[:page])
                  .per(3)
  end   
  
  def edit
    @user = Current.user
  end  

  def update
    @user = Current.user

    if @user.update(my_page_params)
      redirect_to my_page_path, notice: "冒険者情報を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def unsubscribe
    @user = Current.user
  end

  def favorites
    @posts = Current.user.favorite_posts.order(created_at: :desc, id: :desc).page(params[:page]).per(3)
  end  

  def destroy
    @user = Current.user
    @user.destroy
    reset_session

    redirect_to user_signup_path, notice: "退会しました。"
  end  

  def followings
    @followings = Current.user.followings
  end
  
  def followers
    @followers = Current.user.followers
  end  

  def feed
    @posts = Post.where(user_id: Current.user.followings.select(:id)).order(created_at: :desc, id: :desc).page(params[:page]).per(3)
  end  


  private

  def my_page_params
    params.require(:user).permit(:username, :email_address, :profile_image)
  end  

  def ensure_guest_user
    if Current.user.guest_user?
      redirect_to my_page_path, notice: "ゲストユーザーはプロフィール編集をできません。"
    end
  end

end

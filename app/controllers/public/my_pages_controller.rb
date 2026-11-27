class Public::MyPagesController < Public::ApplicationController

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

  def destroy
    @user = Current.user
    @user.destroy
    reset_session

    redirect_to root_path, notice: "退会しました。"
  end  



  private

  def my_page_params
    params.require(:user).permit(:username, :email_address, :profile_image)
  end  
end

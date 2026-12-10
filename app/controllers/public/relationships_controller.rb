class Public::RelationshipsController < Public::ApplicationController

  def create
    @user = User.find(params[:public_user_id])
    Current.user.follow(@user)
    redirect_to public_user_path(@user), status: :see_other
  end

  def destroy
    @user = User.find(params[:public_user_id])
    Current.user.unfollow(@user)
    redirect_to public_user_path(@user), status: :see_other
  end


end

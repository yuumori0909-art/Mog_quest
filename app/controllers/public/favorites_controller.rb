class Public::FavoritesController < Public::ApplicationController
  before_action :ensure_member, only: [:create, :destroy]

  def create
    @post = Post.find(params[:post_id])

    @favorite = @post.favorites.create(user: Current.user)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to request.referrer }
    end
  end

  def destroy
    @post = Post.find(params[:post_id])
    @favorite = @post.favorites.find_by(user: Current.user)

    @favorite.destroy if @favorite

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to request.referrer }
    end
  end

  private

  def ensure_member
    return unless Current.user.guest_user?

    redirect_to my_page_path, alert: "ゲストはいいね機能を利用できません", status: :see_other
  end  


end

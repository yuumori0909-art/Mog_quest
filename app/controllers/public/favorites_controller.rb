class Public::FavoritesController < Public::ApplicationController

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


end

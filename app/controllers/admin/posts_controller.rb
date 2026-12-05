class Admin::PostsController < Admin::ApplicationController

  def index
    @posts = Post.order(id: :desc).page(params[:page]).per(3)
  end
  
  def show
    @post = Post.find(params[:id])
  end
  
  def destroy
    @post = Post.find(params[:id])

    if @post.destroy
      redirect_to admin_posts_path, notice: "投稿を削除しました。"
    else
      redirect_to admin_post_path(@post), alert: "投稿削除に失敗しました。"
    end 
  end

end

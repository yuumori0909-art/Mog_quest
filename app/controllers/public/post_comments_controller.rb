class Public::PostCommentsController < Public::ApplicationController

  def create
    @post = Post.find(params[:post_id])

    if Current.user.guest_user?
      redirect_to post_path(@post), alert: "ゲストはコメントを投稿できません。"
      return
    end

    @post_comment = @post.post_comments.build(post_comment_params)
    @post_comment.user = Current.user

    if @post_comment.save
      redirect_to post_path(@post), notice: "コメントを投稿しました！"
    else
      @post_comments = @post.post_comments.order(created_at: :desc, id: :desc).page(params[:comment_page]).per(3)
      render "public/posts/show", status: :unprocessable_entity
    end     
  end

  def destroy
    @post = Post.find(params[:post_id])
    @post_comment = @post.post_comments.where(user: Current.user).find(params[:id])

    if @post_comment.destroy
      redirect_to post_path(@post), notice: "コメントを削除しました。"
    end
  end

  private

  def post_comment_params
    params.require(:post_comment).permit(:body)
  end

end

class Public::SearchesController < Public::ApplicationController

  def search
    @target = params[:target]
    @keyword = params[:keyword]
    @match_type = params[:search]

    if @target == "user"
      @users = User.looks(@match_type, @keyword).where.not(id: Current.user.id).page(params[:page]).per(10)
      
    elsif @target == "post"
      @posts = Post.looks(@match_type, @keyword).page(params[:page]).per(3)

    elsif @target == "prefecture"  
      @posts = Post.looks_by_prefecture(@match_type, @keyword).page(params[:page]).per(3)

    elsif @target == "tag"
      @tag = Tag.find(params[:tag_id])
      @posts = @tag.posts.order(created_at: :desc, id: :desc).page(params[:page]).per(3)
      @keyword = @tag.name  
    end    
  end
end

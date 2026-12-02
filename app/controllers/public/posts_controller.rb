class Public::PostsController < Public::ApplicationController

  def new
    @post = Post.new
    set_form_options
  end

  def create
    @post = Post.new(post_params)
    @post.user = Current.user

    tag_names = Array(params.dig(:post, :tag_names))
    tag_names = tag_names.map(&:strip).reject(&:blank?).uniq
    
    if tag_names.any?{|name| name.length > 20}
      @post.errors.add(:base,"タグを20文字以内に修正してください")
      set_form_options
      render :new, status: :unprocessable_entity
      return
    end

    if @post.save

      tags = tag_names.map do |name|
        Tag.find_or_create_by!(name: name)
      end
      @post.tags = tags

      redirect_to post_path(@post), notice:"グルメ冒険を記録しました！！"
    else
      set_form_options
      render :new, status: :unprocessable_entity
    end
  end    

  def index
    region_id = params[:region_id]
    @region = Region.find(region_id)
    @posts = Post.joins(:prefecture)
              .where(prefectures: {region_id: region_id})
              .order(created_at: :desc)
              .page(params[:page])
              .per(3)
  end  

  def show
    @post = Post.find(params[:id])
    @post_comments = @post.post_comments.order(created_at: :desc, id: :desc).page(params[:comment_page]).per(3)
    @post_comment = PostComment.new
  end

  def edit
    @post = Post.find(params[:id])

    unless @post.user_id == Current.user.id
      redirect_to posts_path(region_id: @post.prefecture.region_id)
      return
    end

    @prefectures = Prefecture.all
  end  

  def update
    @post = Current.user.posts.find(params[:id])

    tag_names = Array(params.dig(:post, :tag_names))
    tag_names = tag_names.map(&:strip).reject(&:blank?).uniq
    
    if tag_names.any?{|name| name.length > 20}
      @post.errors.add(:base,"タグを20文字以内に修正してください")
      @prefectures = Prefecture.all
      render :edit, status: :unprocessable_entity
      return
    end  

    remove_photo_ids = remove_photo_params.map(&:to_i)

    remove_signed_ids = @post.photos.attachments.where(id: remove_photo_ids).map { |attachment| attachment.blob.signed_id }

    attributes = post_params.to_h
    attributes["photos"] = Array(attributes["photos"]).reject do |photo|
      remove_signed_ids.include?(photo)
    end

    if @post.update(attributes)

      remove_tag_ids = remove_tag_params.map(&:to_i)
      @post.post_tags
           .where(tag_id: remove_tag_ids)
           .destroy_all
      
      tag_names.each do |name|
        tag = Tag.find_or_create_by!(name: name)
        @post.post_tags.find_or_create_by!(tag: tag)
      end  

      redirect_to post_path(@post), notice: "冒険レポートを更新しました！"
    else
      @prefectures = Prefecture.all
      render :edit, status: :unprocessable_entity
    end
  end    
  
  def destroy
    @post = Current.user.posts.find(params[:id])
    @post.destroy

    redirect_to my_page_path, notice: "冒険レポートを削除しました。"
  end  



  private

  def post_params
    params.require(:post).permit(
      :name, :genre, :access, :description, :shipping_available, :prefecture_id,
      :taste_rating, :price_rating, :repeat_rating, :overall_rating, photos: []
    )
  end  

  def set_form_options
    @regions = Region.order(:id)
    @selected_region_id = params[:region_id].presence || @post.prefecture&.region_id

    @prefectures = 
      if @selected_region_id.present?
        Prefecture.where(region_id: @selected_region_id).order(:code)
      else
        Prefecture.none
      end 
  end

  def remove_tag_params
    params.permit(remove_tag_ids: [])[:remove_tag_ids] || []
  end  

  def remove_photo_params
    params.permit(remove_photo_ids: [])[:remove_photo_ids] || []
  end  

end

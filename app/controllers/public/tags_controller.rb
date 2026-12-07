class Public::TagsController < Public::ApplicationController

  def index
    @keyword = params[:keyword].to_s.strip
    @tags = Tag.joins(:posts).distinct.order(:name)
    @tags = @tags.where("tags.name LIKE ? ESCAPE '!'", "%#{Tag.sanitize_sql_like(@keyword, "!")}%") if @keyword.present?
    @tags = @tags.page(params[:page]).per(10)
  end 

end

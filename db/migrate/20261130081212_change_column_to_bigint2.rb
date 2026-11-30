class ChangeColumnToBigint2 < ActiveRecord::Migration[8.0]
  def change
    change_column :posts, :user_id, :bigint, null: false
    change_column :sessions, :user_id, :bigint, null: false
    change_column :post_tags, :post_id, :bigint, null: false
    change_column :post_tags, :tag_id, :bigint, null: false
    change_column :posts, :prefecture_id, :bigint, null: false
    change_column :posts, :user_id, :bigint, null: false
    change_column :prefectures, :region_id, :bigint, null: false
    change_column :sessions, :user_id, :bigint, null: false
  end
end

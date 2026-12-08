class CreateFavorites < ActiveRecord::Migration[8.0]
  def change
    create_table :favorites do |t|
      t.references :user, type: :bigint,  null: false, foreign_key: true
      t.references :post, type: :bigint,  null: false, foreign_key: true
      t.index [:user_id, :post_id], unique: true

      t.timestamps
    end
  end
end

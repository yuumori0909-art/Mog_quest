class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_one_attached :profile_image
  has_many :posts, dependent: :destroy
  has_many :post_comments, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorite_posts, through: :favorites, source: :post
  
  has_many :reverse_of_relationships, class_name: "Relationship", foreign_key: "followed_id", dependent: :destroy
  has_many :followers, through: :reverse_of_relationships, source: :follower
  
  has_many :relationships, class_name: "Relationship", foreign_key: "follower_id", dependent: :destroy
  has_many :followings, through: :relationships, source: :followed

  #新規登録用バリデーション
  validates :email_address, presence: true, uniqueness: true
  validate :reserve_guest_email, if: :will_save_change_to_email_address?
  validates :username, presence: true, uniqueness: true, length: { maximum: 20 }
  validates :password, length: { minimum: 6 }, allow_nil: true 

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  #ゲストログイン
  GUEST_USER_EMAIL = "guest@example.com"

  def self.guest
    find_or_create_by!(email_address: GUEST_USER_EMAIL) do |user|
      user.instance_variable_set(:@creating_guest, true)
      user.password = SecureRandom.urlsafe_base64
      user.username = "guestuser"
    end
  end

  def guest_user?
    email_address == GUEST_USER_EMAIL
  end

  #検索　定義
  def self.looks(search, keyword)
    if search == "perfect_match"
      where(username: keyword )
    elsif search == "forward_match"
      where("username LIKE ?", "#{keyword}%")
    elsif search == "backward_match"
      where("username LIKE ?", "%#{keyword}")
    elsif search == "partial_match"
      where("username LIKE ?", "%#{keyword}%")
    else
      none
    end
  end

  #フォロー確認
  def follow(user)
    return if self == user || guest_user? || user.guest_user?

    relationships.find_or_create_by(followed_id: user.id)
  end
  
  def unfollow(user)
    relationships.find_by(followed_id: user.id)&.destroy
  end
  
  def following?(user)
    followings.include?(user)
  end  


  private

  def reserve_guest_email
    if guest_user? && !@creating_guest
      errors.add(:email_address,"はゲストユーザー専用のため使用できません。")
    end
  end    
  
end

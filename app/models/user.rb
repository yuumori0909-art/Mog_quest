class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_one_attached :profile_image
  has_many :posts, dependent: :destroy
  has_many :post_comments, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorite_posts, through: :favorites, source: :post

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

  private

  def reserve_guest_email
    if guest_user? && !@creating_guest
      errors.add(:email_address,"はゲストユーザー専用のため使用できません。")
    end
  end    
  
end

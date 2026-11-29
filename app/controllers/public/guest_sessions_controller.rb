class Public::GuestSessionsController < Public::ApplicationController
  allow_unauthenticated_access only: :create

  def create
    user = User.guest
    start_new_session_for(user)
    redirect_to my_page_path, notice: "guestuserでログインしました。"
  end  
end

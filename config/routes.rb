Rails.application.routes.draw do

  root to: "public/homes#top"

  # 会員側
  scope module: :public do

    get  "/users/sign_up", to: "registrations#new", as: :user_signup
    post "/users",         to: "registrations#create", as: :users

    get    "/users/sign_in",  to: "sessions#new",     as: :new_session
    post   "/users/sign_in",  to: "sessions#create",  as: :session
    delete "/users/sign_out", to: "sessions#destroy", as: :destroy_session

    #ゲストログイン
    post "guest_sign_in", to: "guest_sessions#create", as: :guest_sign_in

    resource :my_page, path: "mypage", only: [:show, :edit, :update, :destroy], controller: "my_pages" do
      collection do
        get :unsubscribe
        get :favorites
        get :followings
        get :followers
        get :feed
      end
    end

    resources :users, only: [:index, :show], as: :public_users do
      resource :relationship, only: [:create, :destroy]

      member do
        get :followings
        get :followers
      end      
    end  

    resources :posts do
      resources :post_comments, only: [:create, :destroy]
      resource :favorite, only: [:create, :destroy]
    end  

    #冒険の地図用
    get "/map", to: "maps#show", as: :adventure_map

    #検索
    get "search", to: "searches#search", as: :search

    #タグ
    resources :tags, only: [:index]

    resources :passwords, param: :token
  end

  # 管理者用
  namespace :admin do

    resource :session, only: [:new, :create, :destroy]
    resources :users, only: [:index, :show, :destroy]
    resources :posts, only: [:index, :show, :destroy]

    get "/", to: "homes#top", as: :top
  end

  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end

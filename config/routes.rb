Rails.application.routes.draw do
  # 管理者認証を導入するまでは、開発・テスト環境だけで利用する。
  if Rails.env.local?
    namespace :admin do
      resources :lodgings
      get :reservations, to: "sections#reservations"
      get :users, to: "sections#users"
    end
  end

  # Render の起動確認に使う。DB への接続は検査しない。
  get "up" => "rails/health#show", as: :rails_health_check
end

Rails.application.routes.draw do
  # Render の起動確認に使う。DB への接続は検査しない。
  get "up" => "rails/health#show", as: :rails_health_check
end

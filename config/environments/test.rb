Rails.application.configure do
  config.action_controller.allow_forgery_protection = false
  config.action_controller.raise_on_missing_callback_actions = true
  config.action_dispatch.show_exceptions = :rescuable
  config.action_mailer.default_url_options = { host: "example.com" }
  config.action_mailer.delivery_method = :test
  config.active_storage.service = :test
  config.cache_store = :null_store
  config.consider_all_requests_local = true
  # 本番での読み込みエラーを検出するため、CI では全クラスを読み込む。
  config.eager_load = ENV["CI"].present?
  config.enable_reloading = false
  config.public_file_server.headers = { "cache-control" => "public, max-age=3600" }
end

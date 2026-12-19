require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.active_record.attributes_for_inspect = [ :id ]
  config.active_record.dump_schema_after_migration = false
  config.active_storage.service = :local
  config.active_support.report_deprecations = false
  # Render のプロキシで TLS を終端するため、Rails でもリクエストを HTTPS として扱う。
  config.assume_ssl = true
  config.cache_store = :memory_store
  config.eager_load = true
  config.enable_reloading = false
  config.force_ssl = true
  config.i18n.fallbacks = true
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")
  config.log_tags = [ :request_id ]
  config.logger = ActiveSupport::TaggedLogging.logger(STDOUT)
  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }
  config.silence_healthcheck_path = "/up"
  config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }
end

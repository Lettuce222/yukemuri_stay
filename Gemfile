source "https://rubygems.org"

ruby file: ".ruby-version"

gem "bootsnap", require: false
gem "devise"
gem "image_processing"
gem "importmap-rails"
gem "pg"
gem "propshaft"
gem "puma"
gem "rails"
# libvips がない環境でも Rails を起動できるよう、画像処理が必要になるまで読み込みを遅らせる。
gem "ruby-vips", require: false
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "turbo-rails"
gem "tzinfo-data", platforms: %i[ windows jruby ]

group :development, :test do
  gem "brakeman", require: false
  gem "bundler-audit", require: false
  # デバッガを使わないときの起動を軽くするため、最初のブレークポイントまで初期化を遅らせる。
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "factory_bot_rails"
  gem "rspec-rails"
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
end

group :test do
  gem "axe-core-capybara", require: "axe-capybara"
  gem "axe-core-rspec", require: "axe-rspec"
  gem "capybara"
  gem "selenium-webdriver"
end

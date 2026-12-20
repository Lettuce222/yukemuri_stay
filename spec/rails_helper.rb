require "spec_helper"

ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"

abort("テスト環境でのみ実行してください") unless Rails.env.test?

require "rspec/rails"

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  config.include ActiveSupport::Testing::TimeHelpers
  config.include FactoryBot::Syntax::Methods

  config.before(type: :system) do
    Capybara.enable_aria_label = true
    driven_by :selenium, using: :headless_chrome, screen_size: [ 1280, 900 ]
  end

  # Capybara 3.40 の一括消去を Chrome が拒否するため、ブラウザごと終了する。
  config.after(type: :system) { page.driver.quit }

  config.use_transactional_fixtures = true

  config.filter_rails_from_backtrace!
end

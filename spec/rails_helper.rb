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

  config.before(type: :system) do |example|
    Capybara.enable_aria_label = true
    driven_by :selenium, using: :headless_chrome

    # Chromeの再起動後も、ウィンドウの最小幅に左右されず指定した表示領域で検査する。
    width, height = example.metadata.fetch(:viewport, [ 1280, 900 ])
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width:, height:, deviceScaleFactor: 1, mobile: false)
  end

  # Capybara 3.40 の一括消去を Chrome が拒否するため、ブラウザごと終了する。
  config.after(type: :system) { page.driver.quit }

  config.use_transactional_fixtures = true

  config.filter_rails_from_backtrace!
end

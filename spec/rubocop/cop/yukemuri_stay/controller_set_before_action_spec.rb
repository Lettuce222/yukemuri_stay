require "rubocop"
require "rubocop/rspec/cop_helper"
require "rubocop/rspec/expect_offense"
require_relative "../../../../lib/rubocop/cop/yukemuri_stay/controller_set_before_action"

RSpec.describe RuboCop::Cop::YukemuriStay::ControllerSetBeforeAction do
  include CopHelper
  include RuboCop::RSpec::ExpectOffense

  subject(:cop) { described_class.new(nil, display_cop_names: false) }

  it "アクションでの set_* の直接呼び出しを指摘する" do
    expect_offense(<<~RUBY)
      class LodgingsController < ApplicationController
        def index
          set_filters
          ^^^^^^^^^^^ Register `set_filters` with `before_action` instead of calling it in an action.
        end
      end
    RUBY
  end

  it "条件分岐内で self 経由で呼び出した場合も指摘する" do
    expect_offense(<<~RUBY)
      class LodgingsController < ApplicationController
        def show
          self.set_lodging if params[:id]
               ^^^^^^^^^^^ Register `set_lodging` with `before_action` instead of calling it in an action.
        end
      end
    RUBY
  end

  it "set_* の before_action で except: を指摘する" do
    expect_offense(<<~RUBY)
      class LodgingsController < ApplicationController
        before_action :set_lodging, except: :index
                                    ^^^^^^ Use `only:` to specify the actions for a `set_*` callback.
      end
    RUBY
  end

  it "複数のコールバックに文字列の set_* が含まれる場合も指摘する" do
    expect_offense(<<~RUBY)
      class LodgingsController < ApplicationController
        before_action :authenticate_user!, "set_filters", except: %i[show edit]
                                                          ^^^^^^ Use `only:` to specify the actions for a `set_*` callback.
      end
    RUBY
  end

  it "only: による指定、全アクションへの登録、set_* 以外の except: を許可する" do
    expect_no_offenses(<<~RUBY)
      class LodgingsController < ApplicationController
        before_action :authenticate_user!, except: :index
        before_action :set_account
        before_action :set_filters, only: :index
        before_action :set_lodging, only: %i[show edit update destroy]
      end
    RUBY
  end

  it "別のオブジェクトのメソッドやアクション以外からの呼び出しを指摘しない" do
    expect_no_offenses(<<~RUBY)
      class LodgingsController < ApplicationController
        def index
          response.set_header("X-Page", "1")
        end

        def self.configure
          set_defaults
        end

        class << self
          def prepare
            set_defaults
          end
        end

        protected

        def prepare
          set_defaults
        end

        private

        def set_filters
          set_defaults
        end
      end
    RUBY
  end
end

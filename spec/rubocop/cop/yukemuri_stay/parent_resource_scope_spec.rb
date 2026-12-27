require "rubocop"
require "rubocop/rspec/cop_helper"
require "rubocop/rspec/expect_offense"
require_relative "../../../../lib/rubocop/cop/yukemuri_stay/parent_resource_scope"

RSpec.describe RuboCop::Cop::YukemuriStay::ParentResourceScope do
  include CopHelper
  include RuboCop::RSpec::ExpectOffense

  subject(:cop) { described_class.new(config, display_cop_names: false) }

  let(:config) do
    RuboCop::Config.new(
      described_class.cop_name => { "ParentResources" => { "Admin::Lodgings" => "lodging" } }
    )
  end

  it "子の Controller に親取得用のメソッドを定義すると一度だけ指摘する" do
    expect_offense(<<~RUBY)
      class Admin::Lodgings::RoomTypesController < Admin::BaseController
        before_action :set_lodging

        private

        def set_lodging
            ^^^^^^^^^^^ Load `lodging` in the namespace's base controller or a shared concern.
          @lodging = Lodging.find(params.expect(:lodging_id))
        end
      end
    RUBY
  end

  it "アクションで親 ID から直接取得する場合も指摘する" do
    expect_offense(<<~RUBY)
      class Admin::Lodgings::RoomTypesController < Admin::Lodgings::BaseController
        def index
          @lodging = Lodging.find(params.expect(:lodging_id))
                             ^^^^ Load `lodging` in the namespace's base controller or a shared concern.
        end
      end
    RUBY
  end

  it "before_action のブロックに親取得を直接書くと指摘する" do
    expect_offense(<<~RUBY)
      class Admin::Lodgings::RoomTypesController < Admin::BaseController
        before_action do
          @lodging = current_user.lodgings.find(params[:lodging_id])
                                           ^^^^ Load `lodging` in the namespace's base controller or a shared concern.
        end
      end
    RUBY
  end

  it "子を親の関連を経由せずに取得すると指摘する" do
    expect_offense(<<~RUBY)
      class Admin::Lodgings::RoomTypesController < Admin::Lodgings::BaseController
        def set_room_type
          @room_type = RoomType.find(params.expect(:id))
                                ^^^^ Look up the record through `@lodging.room_types`.
        end
      end
    RUBY
  end

  it "モジュールで囲んだ Controller やスコープを挟む取得も検査する" do
    expect_offense(<<~RUBY)
      module Admin::Lodgings
        class RoomTypesController < BaseController
          def show
            @room_type = ::RoomType.includes(:image).find_by!(id: params[:id])
                                                     ^^^^^^^^ Look up the record through `@lodging.room_types`.
          end
        end
      end
    RUBY
  end

  it "基底 Controller や Concern で親を取得し、子を親の関連から取得できる" do
    expect_no_offenses(<<~RUBY)
      module Admin::Lodgings::LodgingScoped
        def set_lodging
          @lodging = current_user.lodgings.find(params.expect(:lodging_id))
        end
      end

      class Admin::Lodgings::BaseController < Admin::BaseController
        before_action :set_lodging

        def set_lodging
          @lodging = Lodging.find(params.expect(:lodging_id))
        end
      end

      class Admin::Lodgings::RoomTypesController < Admin::Lodgings::BaseController
        def set_room_type
          @room_type = @lodging.room_types.find(params.expect(:id))
        end
      end
    RUBY
  end

  it "宿自身の Controller や対象外の名前空間では制限しない" do
    expect_no_offenses(<<~RUBY)
      class Admin::LodgingsController < Admin::BaseController
        def set_lodging
          @lodging = Lodging.find(params.expect(:id))
        end
      end

      class Admin::RoomTypesController < Admin::BaseController
        def set_room_type
          @room_type = RoomType.find(params.expect(:id))
        end
      end
    RUBY
  end
end

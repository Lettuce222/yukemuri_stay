class Admin::Lodgings::RoomTypesController < Admin::Lodgings::BaseController
  before_action :set_room_type, only: %i[edit update destroy]

  def index
    @room_types = @lodging.room_types.with_attached_image.order(:display_order)
  end

  def new
    next_order = @lodging.room_types.maximum(:display_order).to_i + 1
    @room_type = @lodging.room_types.build(display_order: next_order)
  end

  def create
    @room_type = @lodging.room_types.build(room_type_params)
    if @room_type.save
      redirect_to admin_lodging_room_types_path(@lodging, @filters), notice: "部屋タイプを登録しました。", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @room_type.update(room_type_params)
      redirect_to admin_lodging_room_types_path(@lodging, @filters), notice: "部屋タイプを更新しました。", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @room_type.destroy!
    redirect_to admin_lodging_room_types_path(@lodging, @filters), notice: "部屋タイプを削除しました。", status: :see_other
  end

  private
    def set_room_type
      @room_type = @lodging.room_types.find(params.expect(:id))
    end

    def room_type_params
      attributes = params.expect(room_type: %i[
        name capacity base_price description display_order image remove_image
      ])

      remove_image = attributes.delete(:remove_image) == "1"
      attributes[:image] = nil if remove_image && attributes[:image].blank?

      attributes
    end
end

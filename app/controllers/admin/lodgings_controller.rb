class Admin::LodgingsController < Admin::BaseController
  before_action :set_lodging, only: %i[show edit update destroy]
  before_action :set_filters
  before_action :set_lodgings, only: %i[index show new edit]

  def index
  end

  def show
  end

  def new
    @lodging = Lodging.new
  end

  def create
    @lodging = Lodging.new(lodging_params)
    if @lodging.save
      redirect_to admin_lodging_path(@lodging, @filters), notice: "宿を登録しました。", status: :see_other
    else
      set_lodgings
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @lodging.update(lodging_params)
      redirect_to admin_lodging_path(@lodging, @filters), notice: "宿を更新しました。", status: :see_other
    else
      set_lodgings
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @lodging.destroy!
    redirect_to admin_lodgings_path(@filters), notice: "宿を削除しました。", status: :see_other
  end

  private
    def set_filters
      @filters = {}
      @filters[:q] = params[:q].strip if params[:q].is_a?(String) && params[:q].present?
      @filters[:status] = params[:status] if %w[visible hidden].include?(params[:status])
    end

    def set_lodgings
      return if turbo_frame_request_id == "lodging_panel" && !notice

      matches = Lodging.matching(@filters[:q])
      @counts = matches.group(:visible).count
      matches = matches.where(visible: @filters[:status] == "visible") if @filters[:status]
      @lodgings = matches.with_attached_image.order(id: :desc)
      render partial: "list_frame" if request.get? && turbo_frame_request_id == "lodging_list"
    end

    def set_lodging
      @lodging = Lodging.find(params[:id])
    end

    def lodging_params
      attributes = params.expect(lodging: %i[name lodging_type prefecture address phone_number description visible image remove_image])
      attributes[:image] = nil if attributes.delete(:remove_image) == "1" && attributes[:image].blank?
      attributes
    end
end

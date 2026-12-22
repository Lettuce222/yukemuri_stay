class Admin::Lodgings::BaseController < Admin::BaseController
  before_action :set_lodging
  before_action :set_filters
  before_action :set_lodgings

  private
    def set_lodging
      @lodging = Lodging.find(params.expect(:lodging_id))
    end

    def set_filters
      name = params[:name]
      prefecture = params[:prefecture]
      @filters = {}
      @filters[:name] = name.strip if name.is_a?(String) && name.present?
      @filters[:prefecture] = prefecture if prefecture.is_a?(String) && prefecture.present?
      @filters[:status] = params[:status] if %w[visible hidden].include?(params[:status])
    end

    def set_lodgings
      @lodgings = Lodging.filtered_by(**@filters).with_attached_image.order(id: :desc)
    end
end

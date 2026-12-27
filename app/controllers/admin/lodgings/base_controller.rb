class Admin::Lodgings::BaseController < Admin::BaseController
  before_action :set_lodging

  private
    def set_lodging
      @lodging = Lodging.find(params.expect(:lodging_id))
    end
end

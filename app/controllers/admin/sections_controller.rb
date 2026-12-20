class Admin::SectionsController < Admin::BaseController
  def reservations
    render :pending, locals: { title: "予約一覧" }
  end

  def users
    render :pending, locals: { title: "ユーザー" }
  end
end

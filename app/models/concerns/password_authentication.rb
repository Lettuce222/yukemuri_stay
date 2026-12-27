module PasswordAuthentication
  extend ActiveSupport::Concern

  included do
    # bcryptの72バイト上限に合わせ、1文字1バイトの半角英数字・記号に限定する。
    devise :database_authenticatable, :validatable, password_length: 6..72

    # 氏名だけの更新でパスワードの再入力を求めないよう、未入力時は文字種の検証を省く。
    validates :password, format: { with: /\A[!-~]+\z/, message: "は半角英数字・記号で入力してください（空白は使えません）" }, allow_blank: true
  end
end

FactoryBot.define do
  factory :user do
    name { "山田太郎" }
    sequence(:email) { |n| "user#{n}@example.test" }
    password { "sample-password" }
    password_confirmation { password }
  end
end

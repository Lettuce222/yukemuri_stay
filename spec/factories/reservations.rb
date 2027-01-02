FactoryBot.define do
  factory :reservation do
    user
    room_type
    check_in_date { Date.tomorrow }
    night_count { 1 }
    adult_count { 1 }
    total_price { 13_200 }
  end
end

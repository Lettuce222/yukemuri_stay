FactoryBot.define do
  factory :reservation do
    user
    room_type { association(:room_type, lodging: association(:lodging, visible: true)) }
    check_in_date { Date.tomorrow }
    night_count { 1 }
    adult_count { 1 }
    total_price { 13_200 }
  end
end

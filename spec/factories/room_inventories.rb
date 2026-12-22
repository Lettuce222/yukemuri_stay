FactoryBot.define do
  factory :room_inventory do
    room_type
    stay_date { Date.tomorrow }
    remaining_rooms { 1 }
  end
end

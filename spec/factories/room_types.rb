FactoryBot.define do
  factory :room_type do
    lodging
    sequence(:name) { |n| "和室#{n}" }
    capacity { 4 }
    base_price { 12_000 }
    sequence(:display_order)
  end
end

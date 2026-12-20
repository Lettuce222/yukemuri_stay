FactoryBot.define do
  factory :lodging do
    name { "湯けむり荘" }
    prefecture { "群馬県" }
    address { "吾妻郡草津町草津1番地" }
    phone_number { "0279-00-0000" }
    lodging_type { :ryokan }
    description { "湯畑から徒歩5分の温泉宿です。\n露天風呂があります。" }
  end
end

FactoryBot.define do
  factory :seller do
    association     :company
    sequence(:name)     { |n| "Vendedor #{n}" }
    sequence(:username) { |n| "vendedor#{n}" }
    sequence(:email)    { |n| "vendedor#{n}@test.com" }
    password            { "password123" }
    role                { "seller" }
    active              { true }
  end

  trait :admin do
    role { "admin" }
  end
end

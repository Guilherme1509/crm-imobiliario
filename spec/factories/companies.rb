FactoryBot.define do
  factory :company do
    sequence(:name) { |n| "Equipe Fred #{n}" }
    settings        { { duplicate_check: true } }
    business_hours  { {} }
  end
end

FactoryBot.define do
  factory :lead do
    association    :company
    association    :seller
    sequence(:name)  { |n| "Lead #{n}" }
    sequence(:phone) { |n| "61999#{n.to_s.rjust(6,'0')}" }
    stage          { 'novo' }
    source         { 'manual' }
    interest_type  { 'indefinido' }
    received_at    { Time.current }
  end

  trait :em_atendimento do
    stage { 'em_atendimento' }
  end

  trait :favorito do
    is_favorite { true }
  end

  trait :sem_interacao do
    last_interaction_at { nil }
  end
end

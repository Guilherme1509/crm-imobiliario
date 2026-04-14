FactoryBot.define do
  factory :activity do
    association    :lead
    association    :seller
    kind           { 'retorno' }
    status         { 'pendente' }
    scheduled_at   { 1.day.from_now }
  end
end

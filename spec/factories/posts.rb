FactoryBot.define do
  factory :post do
    sequence(:title) { |n| "Entrada de prueba #{n}" }
    sequence(:slug) { |n| "entrada-de-prueba-#{n}" }
    intro { "Introducción breve de la entrada." }
    body { "## Subtítulo\n\nContenido en **Markdown**." }
    status { "draft" }
    association :user

    trait :draft do
      status { "draft" }
      publish_at { nil }
      published_at { nil }
    end

    trait :scheduled do
      status { "scheduled" }
      publish_at { 2.days.from_now }
      published_at { nil }
    end

    trait :published do
      status { "published" }
      published_at { 1.hour.ago }
    end
  end
end

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "invitado#{n}@vaibmi.test" }
    password { "contrasena-segura-123" }

    trait :admin do
      role { "admin" }
    end

    trait :invited do
      password { nil }
    end
  end
end

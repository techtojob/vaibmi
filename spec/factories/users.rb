FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "autor#{n}@vaibmi.test" }
    password { "contrasena-segura-123" }
  end
end

# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:username) { |n| "user#{n}" }
    password { 'password123' }
    name { Faker::Name.name }
    email { Faker::Internet.email }
    phone { Faker::Number.number(digits: 10).to_s }
    role { 'administrator' }
    active { true }

    trait :administrator do
      role { 'administrator' }
    end

    trait :doctor do
      role { 'doctor' }
    end

    trait :inactive do
      active { false }
    end
  end
end

# frozen_string_literal: true

FactoryBot.define do
  factory :hospital_user do
    hospital
    user
    active { true }

    trait :inactive do
      active { false }
    end
  end
end

# frozen_string_literal: true

FactoryBot.define do
  factory :patient do
    hospital
    sequence(:patient_id) { |n| "UHID#{n.to_s.rjust(6, '0')}" }
    registration_no { Faker::Number.number(digits: 8).to_s }
    name { Faker::Name.name }
    phone { Faker::Number.number(digits: 10).to_s }
    email { Faker::Internet.email }
    date_of_birth { Faker::Date.birthday(min_age: 18, max_age: 80) }
    gender { %w[male female other].sample }
  end
end

# frozen_string_literal: true

FactoryBot.define do
  factory :hospital do
    name { Faker::Company.name }
    sequence(:code) { |n| "HOSP#{n.to_s.rjust(3, '0')}" }
    address { Faker::Address.street_address }
    city { Faker::Address.city }
    state { Faker::Address.state }
    phone { "0#{Faker::Number.number(digits: 10)}" }
    email { Faker::Internet.email }
    active { true }
  end
end

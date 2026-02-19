# frozen_string_literal: true

FactoryBot.define do
  factory :comment do
    association :user
    association :article
    body { 'A comment body.' }
    parent_id { nil }
  end
end

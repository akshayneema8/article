# frozen_string_literal: true

FactoryBot.define do
  factory :article do
    association :user
    title { 'Test Article' }
    body { 'This is the body of the article.' }
  end
end

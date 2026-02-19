# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:articles).dependent(:destroy) }
    it { is_expected.to have_many(:comments).dependent(:destroy) }
    it { is_expected.to have_many(:active_follows).class_name('Follow').with_foreign_key(:follower_id).dependent(:destroy) }
    it { is_expected.to have_many(:passive_follows).class_name('Follow').with_foreign_key(:followed_id).dependent(:destroy) }
    it { is_expected.to have_one(:notification_setting).dependent(:destroy) }
    it { is_expected.to have_many(:notifications).dependent(:destroy) }
    it { is_expected.to have_many(:reactions).dependent(:destroy) }
  end

  describe 'validations' do
    subject { build(:user) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:username) }
  end
end

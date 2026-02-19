# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ArticlePolicy, type: :policy do
  subject(:policy) { described_class.new(user, article) }

  let(:article) { create(:article, user: owner) }
  let(:owner) { create(:user) }
  let(:other_user) { create(:user) }

  context 'when user is guest (nil)' do
    let(:user) { nil }

    it { expect(policy.index?).to be true }
    it { expect(policy.show?).to be true }
    it { expect(policy.create?).to be false }
    it { expect(policy.update?).to be false }
    it { expect(policy.destroy?).to be false }
  end

  context 'when user is the owner' do
    let(:user) { owner }

    it { expect(policy.create?).to be true }
    it { expect(policy.update?).to be true }
    it { expect(policy.destroy?).to be true }
  end

  context 'when user is another logged-in user' do
    let(:user) { other_user }

    it { expect(policy.create?).to be true }
    it { expect(policy.update?).to be false }
    it { expect(policy.destroy?).to be false }
  end
end

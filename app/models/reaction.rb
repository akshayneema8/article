class Reaction < ApplicationRecord
  REACTION_TYPES = %w[like love laugh wow sad angry].freeze

  belongs_to :user
  belongs_to :reactable, polymorphic: true

  validates :reaction_type, presence: true, inclusion: { in: REACTION_TYPES }
  validates :user_id, uniqueness: { scope: %i[reactable_type reactable_id], message: 'can only react once per item' }
end


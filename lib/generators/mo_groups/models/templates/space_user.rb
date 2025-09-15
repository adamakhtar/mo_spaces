class SpaceUser < ApplicationRecord
  belongs_to :user
  belongs_to :space

  enum :role, {owner: 0, admin: 1, standard: 2}, suffix: true

  validates :user_id, presence: true
  validates :space_id, presence: true
end

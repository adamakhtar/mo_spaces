class SpaceUser < ApplicationRecord
  TOMBSTONE_ATTRIBUTES = [:email]

  belongs_to :user, optional: true
  belongs_to :space

  scope :alive, -> { where.not(role: :tombstoned) }

  enum :role, {owner: 0, admin: 1, standard: 2, tombstoned: 100}, suffix: true

  validates :user_id, presence: true, unless: :tombstoned_role?
  validates :space_id, presence: true

  def prepare_for_tombstone
    TOMBSTONE_ATTRIBUTES.each do |attribute|
      self[attribute] = user[attribute]
    end

    self.user_id = nil
    self.tombstoned_at = Time.current
    self.role = :tombstoned
  end

  def prepare_for_ressurrection(user:, role:)
    TOMBSTONE_ATTRIBUTES.each do |attribute|
      self[attribute] = nil
    end

    self.user_id = user.id
    self.tombstoned_at = nil
    self.role = role
  end
end

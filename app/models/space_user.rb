class SpaceUser < ApplicationRecord
  OWNER_ROLE = :owner
  ADMIN_ROLE = :admin
  STANDARD_ROLE = :standard
  TOMBSTONED_ROLE = :tombstoned
  ROLES_ENUM_MAPPING = { OWNER_ROLE => 0, ADMIN_ROLE => 1, STANDARD_ROLE => 2, TOMBSTONED_ROLE => 100 }.freeze
  ALIVE_ROLES = [ OWNER_ROLE, ADMIN_ROLE, STANDARD_ROLE ].freeze
  DEAD_ROLES = [ TOMBSTONED_ROLE ].freeze
  INVITEABLE_ROLES = [ ADMIN_ROLE, STANDARD_ROLE ].freeze
  # Roles that a user can be changed to
  ADJUSTABLE_ROLES = [ ADMIN_ROLE, STANDARD_ROLE ].freeze
  ADJUSTABLE_ROLES_FOR_SELECT = ADJUSTABLE_ROLES.map { |role| [ role.to_s.titleize, role ] }.freeze

  TOMBSTONE_ATTRIBUTES = [ :email ]

  belongs_to :user, optional: true
  belongs_to :space

  scope :having_any_roles, ->(roles) { where(role: roles) }
  scope :having_no_roles, ->(roles) { where.not(role: roles) }
  scope :alive, -> { having_any_roles(ALIVE_ROLES) }
  scope :excluding_owner, -> { having_no_roles([ OWNER_ROLE ]) }

  enum :role, ROLES_ENUM_MAPPING, suffix: true

  validates :user_id, presence: true, unless: :tombstoned_role?
  validates :space_id, presence: true

  #========================================================
  # 🔎 Queries
  #========================================================

  #########################################################
  # 🪄 Commands
  #########################################################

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

  #########################################################
  #  Helper methods
  #########################################################

  TOMBSTONE_ATTRIBUTES.each do |attribute|
    define_method(attribute) do
      tombstoned_role? ? self[attribute] : self.user[attribute]
    end
  end

  def alive_role?
    ALIVE_ROLES.include?(self.role.to_sym)
  end
end

class SpaceInvitation < ApplicationRecord
  ROLES_ENUM_MAPPING = SpaceUser::ROLES_ENUM_MAPPING.slice(SpaceUser::ADMIN_ROLE, SpaceUser::STANDARD_ROLE).freeze
  ROLES = ROLES_ENUM_MAPPING.keys.freeze

  belongs_to :inviter, class_name: "SpaceUser"
  belongs_to :space

  scope :active, -> { where("expires_at > ?", Time.current) }

  has_secure_token :token

  enum :role, ROLES_ENUM_MAPPING, suffix: true

  validates :role, inclusion: { in: ROLES.map(&:to_s) }
  validates :email, presence: true, uniqueness: { scope: :space_id }, format: { with: Devise.email_regexp }
  validates :token, presence: true, uniqueness: true
  validates :expires_at, presence: true
  validates :inviter_id, presence: true
  validates :space_id, presence: true

  before_validation :set_defaults

  def self.find_by_token(token)
    active.find_by(token:)
  end

  def set_defaults
    self.role ||= SpaceUser::STANDARD_ROLE
    self.expires_at ||= 1.day.from_now
  end

  def is_for?(email_address)
    self.email == email_address
  end

  def active?
    !expired?
  end

  def expired?
    expires_at <= Time.current
  end
end

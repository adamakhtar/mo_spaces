class Space < ApplicationRecord
  has_many :space_invitations, dependent: :destroy

  has_many :space_users, dependent: :destroy do
    def lookup_tombstoned(email:)
      self.tombstoned_role.find_by(email:)
    end

    def find_owner
      self.owner_role.take!
    end
  end

  has_many :users, through: :space_users

  validates :name, presence: true, length: { minimum: 3, maximum: 60 }
  validates :subdomain, presence: true, uniqueness: true, length: { minimum: 3, maximum: 16 }, format: { with: -> { MoGroups.config.subdomain_regex }  }

  #========================================================
  # 🔎 Queries
  #========================================================

  def self.all_for_user(user:, having_any_roles: SpaceUser::ALIVE_ROLES)
    self.joins(:space_users).merge(user.space_users.having_any_roles(having_any_roles))
  end

  def self.find_by_invitation_token(token)
    joins(:space_invitations).merge(SpaceInvitation.where(token:)).take!
  end

  def self.ownership_limit_reached_for_user?(user:)
    total_spaces_for(user:, having_any_roles: SpaceUser::OWNER_ROLE) >= MoGroups.config.space_ownership_limit_per_user
  end

  def find_owner
    space_users.find_owner
  end

  def find_space_invitation(space_invitation_id)
    space_invitations.find(space_invitation_id)
  end

  def find_space_invitation_by_token(token)
    space_invitations.find_by_token!(token)
  end

  def find_space_user_by_user!(user)
    space_users.where(user_id: user.id).take!
  end

  def find_space_user(id)
    space_users.alive.find(id)
  end

  def all_space_invitations
    space_invitations.order(created_at: :asc)
  end

  def all_space_users(include_user: true)
    space_user_scope = space_users.order(role: :desc)
    space_user_scope = space_user_scope.includes(:user) if include_user
    space_user_scope
  end

  def all_space_users_excluding_owner
    space_users.alive.excluding_owner.order(role: :asc)
  end

  private

  def self.total_spaces_for(user:, having_any_roles: SpaceUser::ALIVE_ROLES)
    all_for_user(user:, having_any_roles:).count()
  end

  public

  #########################################################
  # 🪄 Commands
  #########################################################

  def self.create_with_owner(user:, attributes: {})
    space = nil
    space_user = nil

    transaction do
      space = self.new(attributes)
      space.save!
      space_user = space.space_users.new(user: user, role: :owner)
      space_user.save!
    end

    { success: true, space: space, space_user: space_user }

  rescue ActiveRecord::RecordInvalid => e
    if e.record.is_a?(Space)
      return { success: false, space: space, error: :invalid_record, invalid_record: e.record }
    end

    raise e # exceptional if space_user
  end

  def invite_user(email:, role:, inviter:)
    space_invitation = space_invitations.new(email:, role:, inviter:)
    if space_invitation.save
      { success: true, space_invitation: space_invitation }
    else
      { success: false, error: :invalid_record, space_invitation: space_invitation }
    end
  end

  def withdraw_invitation(space_invitation_id:)
    space_invitation = find_space_invitation(space_invitation_id)
    if space_invitation.destroy
      { success: true }
    else
      { success: false, error: :invalid_record, space_invitation: space_invitation }
    end
  end

  def verify_invitation(token:, redeemer: nil)
    space_invitation = space_invitations.find_by_token(token)

    {
      success: true,
      space_invitation_status: SpaceInvitationStatus.new(space_invitation:, redeemer:)
    }
  end

  def add_user(user:, role: :standard)
    enforce_user_not_tombstoned!(user:)

    return { success: false, error: :already_member } if space_users.exists?(user: user)
    return { success: false, error: :invalid_role, error_message: "only one owner can exist in a space" } if role == :owner

    space_user = space_users.new(user: user, role: role)

    if space_user.save
      { success: true, space_user: space_user }
    else
      { success: false, error: :invalid_record, invalid_record: space_user }
    end
  end

  def change_role(space_user_id:, role:)
    space_user = space_users.alive.find_by(id: space_user_id)

    return { success: false, error: :not_a_member, error_message: "space user is not a member of the space" } if !space_user
    return { success: false, error: :cannot_change_owner_role, error_message: "owner cannot be changed to a different role" } if space_user.owner_role?

    if space_user.update(role: role)
      { success: true }
    else
      { success: false, error: :invalid_record, invalid_record: space_user }
    end
  end

  def change_owner(to_space_user_id:)
    current_owner = find_owner
    new_owner = space_users.alive.find_by(id: to_space_user_id)
    return { success: false, error: :not_a_member, error_message: "This user is not a member of the space" } if !new_owner
    return { success: false, error: :already_the_owner, error_message: "This user is already the owner of the space" } if new_owner.owner_role?

    self.class.transaction do
      current_owner.update!(role: :admin)
      new_owner.update!(role: :owner)
    end

    { success: true, new_owner: new_owner, old_owner: current_owner }

  rescue ActiveRecord::RecordInvalid => e
    { success: false, error: :invalid_record, invalid_record: e.record, error_message: e.record.errors.full_messages.to_sentence }
  end

  def tombstone_user(user:)
    enforce_user_not_tombstoned!(user:)

    space_user = space_users.find_by(user: user)
    return { success: false, error: :not_a_member, error_message: "user is not a member of the space" } if !space_user
    return { success: false, error: :cannot_tombstone_owner, error_message: "owner cannot be tombstoned" } if space_user.owner_role?

    space_user.prepare_for_tombstone
    if space_user.save

      { success: true }
    else
      { success: false, error: :invalid_record, invalid_record: space_user }
    end
  end

  def ressurect_user(user:, role:)
    space_user = space_users.lookup_tombstoned(email: user.email)
    return { success: false, error: :user_not_tombstoned, error_message: "cannot ressurect a user who is not tombstoned" } if !space_user
    return { success: false, error: :invalid_role, error_message: "cannot assign #{role} role when resurrecting a user" } if role == :owner || role == :tombstoned

    space_user.prepare_for_ressurrection(user:, role:)

    if space_user.save
      { success: true, space_user: space_user }
    else
      { success: false, error: :invalid_record, invalid_record: space_user }
    end
  end

  def update_settings(name:)
    self.assign_attributes(name:)

    if self.save
      { success: true }
    else
      { success: false, error: :invalid_record }
    end
  end

  private

  def enforce_user_not_tombstoned!(user:)
    tombstoned_space_user = space_users.lookup_tombstoned(email: user.email)
    raise UserAlreadyTombstonedError.new(user: user, space: self, space_user: tombstoned_space_user) if tombstoned_space_user
  end

  def subdomain_regex
    MoGroups.config.subdomain_regex
  end

  class UserAlreadyTombstonedError < StandardError
    def initialize(user:, space:, space_user:)
      super("User (#{user.id}) is already tombstoned in space (#{space.id}). Tombstoned at #{space_user.tombstoned_at}")
    end
  end
end

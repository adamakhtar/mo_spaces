class Space < ApplicationRecord
  has_many :space_invitations, dependent: :destroy
  has_many :space_users, dependent: :destroy
  has_many :users, through: :space_users

  def self.create_with_owner(user:)
    space = nil
    space_user = nil

    transaction do
      space = self.new
      space.save!
      space_user = space.space_users.new(user: user, role: :owner)
      space_user.save!
    end

    return {success: true, space: space, space_user: space_user}

  rescue ActiveRecord::RecordInvalid => e
    return {success: false, space: space, space_user: space_user, error: :invalid_record, invalid_record: e.record}
  end

  def add_user(user:, role: :standard)
    return {success: false, error: :already_member} if space_users.exists?(user: user)
    return {success: false, error: :invalid_role, error_message: "only one owner can exist in a space"} if role == :owner

    space_user = space_users.new(user: user, role: role)

    if space_user.save
      return {success: true, space_user: space_user}
    else
      return {success: false, error: :invalid_record, invalid_record: space_user}
    end
  end

  def remove_user(user:)
    space_user = space_users.find_by(user: user)
    return {success: false, error: :not_a_member, error_message: "user is not a member of the space"} if !space_user
    return {success: false, error: :owner_cannot_be_removed, error_message: "owner cannot be removed from a space"} if space_user.owner_role?

    space_user.destroy
    return {success: true}
  end
end

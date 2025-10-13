require "test_helper"

class SpaceTest < ActiveSupport::TestCase
  include MoGroups::Factories
  include MoGroups::ConfigTestHelpers

  #########################################################
  # Validations
  #########################################################

  test "validates subdomain is between 3 and 16 characters" do
    # valid lengths
    space = Space.new(valid_space_attributes(subdomain: "a" * 3))
    assert space.valid?
    space = Space.new(valid_space_attributes(subdomain: "a" * 16))
    assert space.valid?

    # invalid lengths
    space = Space.new(valid_space_attributes(subdomain: "a" * 2))
    refute space.valid?
    space = Space.new(valid_space_attributes(subdomain: "a" * 17))
    refute space.valid?
  end

  test "validates subdomain format according to config" do
    with_stubbed_config(subdomain_regex: /\A[a-z]+\z/) do
      space = Space.new(valid_space_attributes(subdomain: "abc"))
      assert space.valid?

      space = Space.new(valid_space_attributes(subdomain: "123"))
      refute space.valid?
    end
  end

  test "validates subdomain is unique" do
    space = create_space
    space = Space.new(valid_space_attributes(subdomain: space.subdomain))
    refute space.valid?
  end

  test "validates name is between 3 and 60 characters" do
    space = Space.new(valid_space_attributes(name: "a" * 3))
    assert space.valid?
    space = Space.new(valid_space_attributes(name: "a" * 60))
    assert space.valid?

    # invalid lengths
    space = Space.new(valid_space_attributes(name: "a" * 2))
    refute space.valid?
    space = Space.new(valid_space_attributes(name: "a" * 61))
    refute space.valid?
  end

  #########################################################
  # .all_for_user
  #########################################################

  test ".all_for_user returns spaces a user belongs to and is alive in" do
    user = create_user(email: "test@test.com")
    alive_space_a = create_space(name: "Space A")
    alive_space_b = create_space(name: "Space B")
    tombstoned_space_c = create_space(name: "Space C")
    create_space_user(user:, space: alive_space_a, role: :owner)
    create_space_user(user:, space: alive_space_b, role: :standard)
    create_space_user(user:, space: tombstoned_space_c, email: user.email, role: :tombstoned, tombstoned_at: Time.current)
    other_user = create_user(email: "other@test.com")
    other_space = create_space(name: "Space Other")
    create_space_user(user: other_user, space: other_space, role: :standard)

    results = Space.all_for_user(user:)

    assert_equal [ alive_space_a, alive_space_b ].sort, results.sort
  end

  #########################################################
  # .find_by_invitation_token
  #########################################################

  test ".find_by_invitation_token returns the space when given a valid token" do
    space, space_user, _user = create_space_with_user
    space_invitation = create_space_invitation(space: space, email: "invitee@test.com", role: :standard, inviter: space_user)

    result = Space.find_by_invitation_token(space_invitation.token)

    assert_equal space, result
  end

  test ".find_by_invitation_token raises error when given an invalid token" do
    assert_raises ActiveRecord::RecordNotFound do
      Space.find_by_invitation_token("xxx_invalid_token")
    end
  end

  #########################################################
  # .ownership_limit_reached_for_user?
  #########################################################

  test ".ownership_limit_reached_for_user? returns true when user owns more spaces than config allows" do
    with_stubbed_config(space_ownership_limit_per_user: 1) do
      user = create_user(email: "test@test.com")
      space_a = create_space(name: "Space A")
      space_b = create_space(name: "Space B")
      space_c = create_space(name: "Space C")
      create_space_user(user:, space: space_a, role: :owner)
      create_space_user(user:, space: space_b, role: :standard)
      create_space_user(user:, space: space_c, email: user.email, role: :tombstoned, tombstoned_at: Time.current)

      assert Space.ownership_limit_reached_for_user?(user:)
    end
  end

  test ".ownership_limit_reached_for_user? returns false when user owns less spaces than config allows" do
    with_stubbed_config(space_ownership_limit_per_user: 2) do
      user = create_user(email: "test@test.com")
      space_a = create_space(name: "Space A")
      create_space_user(user:, space: space_a, role: :owner)

      refute Space.ownership_limit_reached_for_user?(user:)
    end
  end

  #########################################################
  # #all_space_invitations
  #########################################################

  test "#all_space_invitations returns all space invitations for the space" do
    space, space_user, _user = create_space_with_user
    space_invitation_a = create_space_invitation(space: space, inviter: space_user, email: "invitee1@test.com", role: :standard)
    space_invitation_b = create_space_invitation(space: space, inviter: space_user, email: "invitee2@test.com", role: :admin)
    other_space, other_space_user, _other_user = create_space_with_user(user_args: { email: "other@test.com" })
    _other_space_invitation = create_space_invitation(space: other_space, inviter: other_space_user, email: "other@test.com", role: :standard)

    results = space.all_space_invitations

    assert_equal [ space_invitation_a, space_invitation_b ].sort, results.sort
  end

  #########################################################
  # #all_space_users
  #########################################################

  test ".all_space_users returns all space users for the space" do
    space, space_user, _user = create_space_with_user(user_args: { email: "test@test.com" }, space_user_args: { role: :standard })
    _other_space, _other_space_user, _other_user = create_space_with_user(user_args: { email: "other@test.com" }, space_user_args: { role: :standard })

    results = space.all_space_users

    assert_equal [ space_user ].sort, results.sort
  end

  #########################################################
  # #all_space_users_excluding_owner
  #########################################################

  test "#find_all_space_users_excluding_owner returns all space users excluding the owner" do
    space, _owner_space_user, _owner_user = create_space_with_user(user_args: { email: "test@test.com" }, space_user_args: { role: :owner })
    fellow_user = create_user(email: "fellow@test.com")
    fellow_space_user = create_space_user(space: space, user: fellow_user, role: :standard)

    results = space.all_space_users_excluding_owner

    assert_equal [ fellow_space_user ], results
  end

  #########################################################
  # #find_owner
  #########################################################

  test "#find_owner returns the owner of the space" do
    space, space_user, _user = create_space_with_user(user_args: { email: "test@test.com" }, space_user_args: { role: :owner })
    fellow_user = create_user(email: "fellow@test.com")
    _fellow_space_user = create_space_user(space: space, user: fellow_user, role: :standard)

    owner = space.find_owner

    assert_equal space_user, owner
  end


  #########################################################
  # #find_space_user
  #########################################################

  test "#find_space_user returns the space user for the space if they are alive and found" do
    space, space_user, _user = create_space_with_user(user_args: { email: "test@test.com" }, space_user_args: { role: :standard })
    fellow_user = create_user(email: "fellow@test.com")
    _fellow_space_user = create_space_user(space: space, user: fellow_user, role: :standard)

    results = space.find_space_user(space_user.id)

    assert_equal space_user, results
  end

  test "#find_space_user raises error when the space user is dead" do
    space = create_space
    dead_space_user = create_space_user(space: space, user: nil, email: "test@test.com", role: :tombstoned, tombstoned_at: Time.current)

    assert_raises ActiveRecord::RecordNotFound do
      space.find_space_user(dead_space_user.id)
    end
  end

  test "#find_space_user raises error when the space user is not found" do
    space = create_space

    assert_raises ActiveRecord::RecordNotFound do
      space.find_space_user(99999)
    end
  end

  #########################################################
  # #find_space_invitation
  #########################################################

  test "#find_space_invitation returns the space invitation for the space when found" do
    space, space_user, _user = create_space_with_user
    space_invitation = create_space_invitation(space: space, email: "invitee@test.com", role: :standard, inviter: space_user)

    result = space.find_space_invitation(space_invitation.id)

    assert_equal space_invitation, result
  end

  test "#find_space_invitation raises error when the space invitation is not found" do
    space = create_space

    assert_raises ActiveRecord::RecordNotFound do
      space.find_space_invitation(99999)
    end
  end

  #########################################################
  # #find_space_invitation_by_token
  #########################################################

  test "#find_space_invitation_by_token returns the space invitation for the space when found" do
    space, space_user, _user = create_space_with_user
    space_invitation = create_space_invitation(space: space, email: "invitee@test.com", role: :standard, inviter: space_user)

    result = space.find_space_invitation_by_token(space_invitation.token)

    assert_equal space_invitation, result
  end

  test "#find_space_invitation_by_token raises error when the space invitation is not found" do
    space = create_space

    assert_raises ActiveRecord::RecordNotFound do
      space.find_space_invitation_by_token("xxx_invalid_token")
    end
  end

  #########################################################
  # .create_with_owner
  #########################################################

  test ".create_with_owner is successful with valid user" do
    user = create_user(email: "test@test.com")

    result = Space.create_with_owner(user: user, attributes: valid_space_attributes)

    assert result[:success]

    assert result[:space].is_a?(Space)
    assert result[:space].persisted?

    assert result[:space_user].is_a?(SpaceUser)
    assert result[:space_user].persisted?

    assert_equal user, result[:space_user].user
    assert_equal result[:space], result[:space_user].space
  end

  test ".create_with_owner is unsuccessful with invalid space params" do
    user = User.create(email: "test@test.com")
    result = nil
    assert_no_difference "Space.count", "SpaceUser.count" do
      result = ::Space.create_with_owner(user:, attributes: valid_space_attributes(name: nil))
    end
    refute result[:success]
  end

  test ".create_with_owner raises error with invalid user" do
    assert_no_difference "Space.count", "SpaceUser.count" do
      assert_raises ActiveRecord::RecordInvalid do
        result = ::Space.create_with_owner(user: nil, attributes: valid_space_attributes)
      end
    end
  end

  #########################################################
  # #add_user
  #########################################################

  test "#add_user is successful with valid user and role" do
    space = create_space
    user = create_user
    result = space.add_user(user: user, role: :admin)
    assert result[:success]

    assert result[:space_user].is_a?(SpaceUser)
    assert result[:space_user].persisted?
    assert_equal user, result[:space_user].user
    assert_equal space, result[:space_user].space
    assert_equal "admin", result[:space_user].role
  end

  test "#add_user fails when attempting to add a user as owner" do
    space = create_space
    user = create_user

    result = nil
    assert_no_difference "SpaceUser.count" do
      result = space.add_user(user: user, role: :owner)
    end
    refute result[:success]
    assert_equal :invalid_role, result[:error]
    assert_equal "only one owner can exist in a space", result[:error_message]
  end

  test "#add_user fails when attempting to add a user who is already a member" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: user, role: :standard)

    result = nil
    assert_no_difference "SpaceUser.count" do
      result = space.add_user(user: user, role: :admin)
    end
    refute result[:success]
    assert_equal :already_member, result[:error]
  end

  test "#add_user raises error when attempting to add a user who is already tombstoned in the space" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: nil, email: user.email, role: :tombstoned, tombstoned_at: Time.current)

    assert_no_difference "SpaceUser.count" do
      assert_raises Space::UserAlreadyTombstonedError do
        result = space.add_user(user: user, role: :owner)
        refute result[:success]
      end
    end
  end

   #########################################################
   # #change_role
   #########################################################

   test "#change_role is successful with valid space_user and role" do
     space = create_space
     user = create_user
     space_user = create_space_user(space: space, user: user, role: :standard)

     result = nil
     assert_changes -> { space_user.reload.role }, from: "standard", to: "admin" do
       result = space.change_role(space_user_id: space_user.id, role: :admin)
     end
     assert result[:success]
   end

  test "#change_role fails when attempting to change the role of a space_user who is not a member" do
    space = create_space
    other_user = create_user
    other_space = create_space
    other_space_user = create_space_user(space: other_space, user: other_user, role: :standard)

    result = nil
    assert_no_difference "SpaceUser.count" do
      result = space.change_role(space_user_id: other_space_user.id, role: :admin)
    end
    refute result[:success]
    assert_equal :not_a_member, result[:error]
    assert_equal "space user is not a member of the space", result[:error_message]
  end

  test "#change_role fails when attempting to change the role of the owner" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: user, role: :owner)

    result = nil
    assert_no_changes -> { space_user.reload.role } do
      result = space.change_role(space_user_id: space_user.id, role: :admin)
    end
    refute result[:success]
    assert_equal :cannot_change_owner_role, result[:error]
    assert_equal "owner cannot be changed to a different role", result[:error_message]
  end

  #########################################################
  # #change_owner
  #########################################################

  test "#change_owner is successful and changes the owner to a new user and changes the old owner to admin" do
    space = create_space
    owner_user = create_user
    owner_space_user = create_space_user(space: space, user: owner_user, role: :owner)
    standard_user = create_user(email: "test2@test.com")
    standard_space_user = create_space_user(space: space, user: standard_user, role: :standard)

    result = nil
    assert_changes -> { owner_space_user.reload.role }, from: "owner", to: "admin" do
      assert_changes -> { standard_space_user.reload.role }, from: "standard", to: "owner" do
        result = space.change_owner(to_space_user_id: standard_space_user.id)
      end
    end
    assert result[:success]
  end

  test "#change_owner fails when attempting to change the owner to a user who is not a member" do
    space, owner_space_user, _owner_user = create_space_with_user(user_args: { email: "test@test.com" }, space_user_args: { role: :owner })
    _other_space, other_space_user, _other_user = create_space_with_user(user_args: { email: "other@test.com" }, space_user_args: { role: :standard })

    result = nil
    assert_no_changes -> { SpaceUser.count } do
      result = space.change_owner(to_space_user_id: other_space_user.id)
    end

    owner_space_user.reload
    refute result[:success]
    assert owner_space_user.owner_role?
    assert_equal owner_space_user.space_id, space.id
    assert_equal :not_a_member, result[:error]
    assert_equal "This user is not a member of the space", result[:error_message]
  end

  test "#change_owner fails when attempting to change the owner to the same user" do
    space = create_space
    owner_user = create_user
    owner_space_user = create_space_user(space: space, user: owner_user, role: :owner)

    result = space.change_owner(to_space_user_id: owner_space_user.id)

    refute result[:success]
    assert_equal :already_the_owner, result[:error]
    assert_equal "This user is already the owner of the space", result[:error_message]
  end

  test "#change_owner fails when attempting to change the owner to a space user who is tombstoned" do
    space = create_space
    owner_user = create_user
    owner_space_user = create_space_user(space: space, user: owner_user, role: :owner)
    tombstoned_user = create_user(email: "test2@test.com")
    tombstoned_space_user = create_space_user(space: space, user: nil, email: tombstoned_user.email, role: :tombstoned, tombstoned_at: Time.current)

    assert_no_changes -> { [ tombstoned_space_user.role, owner_space_user.role ] } do
      result = space.change_owner(to_space_user_id: tombstoned_space_user.id)
      refute result[:success]
      assert_equal :not_a_member, result[:error]
      assert_equal "This user is not a member of the space", result[:error_message]
    end
  end

  #########################################################
  # #tombstone_user
  #########################################################

  test "#tombstone_user is successful and orphans the space_user from its user and copies essential attributes across" do
    space = create_space
    user = create_user(email: "test@test.com")
    space_user = create_space_user(space: space, user: user, email: nil, role: :standard)

    result = nil
    assert_changes -> { space_user.reload.user_id }, from: user.id, to: nil do
      result = space.tombstone_user(user: user)
    end

    assert result[:success]
    assert space_user.tombstoned_role?
    assert space_user.tombstoned_at.present?
    # attributes are copied from the user to the space_user
    assert_equal user.email, space_user.email
    # other attributes are not changed
    assert_equal space_user.space_id, space.id
    assert_equal space_user.role, "tombstoned"
  end

  test "#tombstone_user fails when attempting to tomstone a user who is not a member" do
    space = create_space
    user = create_user

    result = space.tombstone_user(user: user)

    refute result[:success]
    assert_equal :not_a_member, result[:error]
    assert_equal "user is not a member of the space", result[:error_message]
  end

  test "#tombstone_user raises error when attempting to tombstone a user who is already tombstoned" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, email: "test@test.com", user: nil, role: :tombstoned, tombstoned_at: Time.now)

    assert_no_changes -> { space_user.attributes } do
      assert_raises Space::UserAlreadyTombstonedError do
        result = space.tombstone_user(user: user)
      end
    end
  end

  test "#tombstone_user fails when attempting to tomstone a user who is the owner" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: user, role: :owner)

    result = nil
    assert_no_changes -> { space_user.attributes } do
      result = space.tombstone_user(user: user)
    end

    refute result[:success]
    assert_equal :cannot_tombstone_owner, result[:error]
    assert_equal "owner cannot be tombstoned", result[:error_message]
  end

  #########################################################
  # #ressurect_user
  #########################################################

  test "#ressurect_user is success when given a user who is tombstoned" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: nil, email: user.email, role: :tombstoned, tombstoned_at: Time.current)

    assert_changes -> { space_user.reload.role }, from: "tombstoned", to: "standard" do
      result = space.ressurect_user(user: user, role: :standard)

      assert result[:success]
      assert result[:space_user].tombstoned_at.blank?
      assert_equal space.id, result[:space_user].space_id
      assert_equal user.id, result[:space_user].user_id
      # tombstoned attributes are blanked out as user is now source of truth
      assert_nil result[:space_user][:email]
      assert_equal user.email, result[:space_user].email
    end
  end

  test "#ressurect_user fails when given a user who is not tombstoned" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: user, role: :standard)

    result = nil
    assert_no_changes -> { space_user.reload.role } do
      result = space.ressurect_user(user: user, role: :standard)
    end

    refute result[:success]
    assert_equal :user_not_tombstoned, result[:error]
    assert_equal "cannot ressurect a user who is not tombstoned", result[:error_message]
    assert_equal user.id, space_user.user_id
  end

  test "#ressurect_user fails when attempting to assign a role of owner" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: nil, email: user.email, role: :tombstoned, tombstoned_at: Time.current)

    result = nil
    assert_no_changes -> { space_user.reload.role } do
      result = space.ressurect_user(user: user, role: :owner)
    end

    refute result[:success]
    assert_equal :invalid_role, result[:error]
    assert_equal "cannot assign owner role when resurrecting a user", result[:error_message]
    assert_nil space_user.user_id
  end

  test "#ressurect_user fails when attempting to assign a role of tombstoned" do
    space = create_space
    user = create_user
    space_user = create_space_user(space: space, user: nil, email: user.email, role: :tombstoned, tombstoned_at: Time.current)

    result = nil
    assert_no_changes -> { space_user.reload.role } do
      result = space.ressurect_user(user: user, role: :tombstoned)
    end

    refute result[:success]
    assert_equal :invalid_role, result[:error]
    assert_equal "cannot assign tombstoned role when resurrecting a user", result[:error_message]
    assert_nil space_user.user_id
  end

  #########################################################
  # #invite_user
  #########################################################

  test "#invite_user is successful with valid params" do
    space, space_user, _user = create_space_with_user

    result = nil
    assert_difference "SpaceInvitation.count", 1 do
      result = space.invite_user(email: "invitee@test.com", role: :standard, inviter: space_user)
    end

    assert result[:success]
    assert result[:space_invitation].is_a?(SpaceInvitation)
    assert result[:space_invitation].persisted?
    assert_equal "invitee@test.com", result[:space_invitation].email
    assert_equal "standard", result[:space_invitation].role
    assert_equal space_user.id, result[:space_invitation].inviter_id
  end

  test "#invite_user fails with invalid params" do
    space, space_user, _user = create_space_with_user

    result = nil
    assert_no_difference "SpaceInvitation.count" do
      result = space.invite_user(email: "invalid-email", role: :standard, inviter: space_user)
    end

    refute result[:success]
    assert_equal :invalid_record, result[:error]
    assert result[:space_invitation].errors.any?
  end

  #########################################################
  # #withdraw_invitation
  #########################################################

  test "#withdraw_invitation is successful with valid id" do
    space, space_user, _user = create_space_with_user
    space_invitation = create_space_invitation(space: space, inviter: space_user, email: "invitee@test.com")

    result = nil
    assert_difference "SpaceInvitation.count", -1 do
      result = space.withdraw_invitation(space_invitation_id: space_invitation.id)
    end

    assert result[:success]
  end

  test "#withdraw_invitation raises error when not found" do
    space = create_space

    assert_raises ActiveRecord::RecordNotFound do
      space.withdraw_invitation(space_invitation_id: 99999)
    end
  end

  #########################################################
  # #update_settings
  #########################################################

  test "#update_settings is successful with valid params and updates the space name" do
    space = create_space
    result = space.update_settings(name: "New Name")
    assert result[:success]
    assert_equal "New Name", space.name
  end

  test "#update_settings fails with invalid params and does not update the space name" do
    space = create_space
    result = space.update_settings(name: nil)
    refute result[:success]
    assert_match "Name can't be blank", space.errors.full_messages.join(", ")
  end
end

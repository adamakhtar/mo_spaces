require "test_helper"

class SpaceUserTest < ActiveSupport::TestCase
  include MoGroups::Factories
  include MoGroups::ConfigTestHelpers

  #########################################################
  # Helper methods
  #########################################################

  test "alive_role? returns true when role is owner, admin or standard" do
    assert SpaceUser.new(role: :owner).alive_role?
    assert SpaceUser.new(role: :admin).alive_role?
    assert SpaceUser.new(role: :standard).alive_role?
    refute SpaceUser.new(role: :tombstoned).alive_role?
  end

  test "email returns the email of the user if the role is not tombstoned" do
    _space, space_user, user = create_space_with_user(
      space_user_args: { email: nil, role: :standard },
      user_args: { email: "test@test.com" }
    )

    assert_equal user.email, space_user.email
  end

  test "email returns the email of the space user if the role is tombstoned" do
    space = create_space
    space_user = create_space_user(
      email: "test@test.com",
      space: space,
      user: nil,
      tombstoned_at: Time.current,
      role: :tombstoned
    )

    assert_equal "test@test.com", space_user.email
  end
end

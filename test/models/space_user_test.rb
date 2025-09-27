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
end

require "test_helper"

class SpaceTest < ActiveSupport::TestCase
  def setup
    delete_model_files
    generate_models
  end

  def teardown
    # delete_model_files
  end

  #########################################################
  # create_with_owner
  #########################################################

  test ".create_with_owner is successful with valid user" do
    user = User.create(email: "test@test.com")
    result = Space.create_with_owner(user: user)

    assert result[:success]

    assert result[:space].is_a?(Space)
    assert result[:space].persisted?

    assert result[:space_user].is_a?(SpaceUser)
    assert result[:space_user].persisted?

    assert_equal user, result[:space_user].user
    assert_equal result[:space], result[:space_user].space
  end

  test ".create_with_owner is unsuccessful with invalid user" do
    result = nil
    assert_no_difference "Space.count", "SpaceUser.count" do
      result = ::Space.create_with_owner(user: nil)
    end
    refute result[:success]
  end

  #########################################################
  # add_user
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

  #########################################################
  # remove_user
  #########################################################

  test "#remove_user is successful with valid user" do
    space = create_space
    owner_user = create_user
    owner_space_user = create_space_user(space: space, user: owner_user, role: :owner)
    standard_user = create_user(email: "test2@test.com")
    standard_space_user = create_space_user(space: space, user: standard_user, role: :standard)

    result = nil
    assert_difference "SpaceUser.where(id: #{standard_space_user.id}).count", -1 do
      result = space.remove_user(user: standard_user)
    end
    assert result[:success]
  end

  test "#remove_user fails when attempting to remove the owner" do
    space = create_space
    owner_user = create_user
    owner_space_user = create_space_user(space: space, user: owner_user, role: :owner)

    result = nil
    assert_no_difference "SpaceUser.count" do
      result = space.remove_user(user: owner_user)
    end
    refute result[:success]
    assert_equal :owner_cannot_be_removed, result[:error]
    assert_equal "owner cannot be removed from a space", result[:error_message]
  end

  test "#remove_user fails when attempting to remove a user who is not a member" do
    space = create_space
    user = create_user

    result = nil
    assert_no_difference "SpaceUser.count" do
      result = space.remove_user(user: user)
    end
    refute result[:success]
    assert_equal :not_a_member, result[:error]
    assert_equal "user is not a member of the space", result[:error_message]
  end

  def delete_model_files
    models_dir = Rails.root.join("app/models")

    models = [
      "space.rb",
      "space_user.rb",
      "space_invitation.rb",
      "user.rb",
    ]

    Dir.entries(models_dir).each do |file|
      if models.include?(file)
        File.delete(models_dir.join(file))
      end
    end
  end

  def generate_models
    Rails::Generators.invoke("mo_groups:models", [], destination_root: Rails.root)
  end
end

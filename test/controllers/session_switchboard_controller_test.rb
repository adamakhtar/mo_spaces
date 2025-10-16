require "test_helper"

class SessionSwitchboardControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  include MoGroups::IntegrationTestHelpers
  include MoGroups::Factories
  include MoGroups::ConfigTestHelpers

  def setup
    # Temporary fix for known issue with devise
    # https://github.com/heartcombo/devise/issues/5794
    Rails.application.reload_routes_unless_loaded
  end

  test "GET sessions_switchboard/ redirects to the lobby when user has a pending invitation to a space to handle" do
    space, space_user, _user = create_space_with_user
    space_invitation = create_space_invitation(inviter: space_user, email: "user@test.com", space:)
    user = create_user(email: "user@test.com")


    # set the token in the session
    get space_invitation_confirmation_path(space_invitation.token)

    sign_in(user)

    get session_switchboard_path

    assert_redirected_to spaces_url(subdomain: nil)
  end

  test "GET sessions_switchboard/ redirects to create a new space when user has no spaces" do
    user = create_user(email: "user@test.com")

    sign_in(user)

    get session_switchboard_path

    assert_redirected_to new_space_url(subdomain: nil)
  end

  test "GET sessions_switchboard/ redirects to the space dashboard when user only has one space" do
    space, _space_user, user = create_space_with_user

    sign_in(user)

    get session_switchboard_path

    assert_redirected_to tenant_root_url(subdomain: space.subdomain)
  end

  test "GET sessions_switchboard/ sign in redirects to last accessed space if known and still exists when user has multiple spaces" do
    _space_a, _space_user, user = create_space_with_user()
    space_b = create_space(name: "SpaceB", subdomain: "spaceb")
    create_space_user(space: space_b, user: user, role: :owner)

    sign_in(user)

    # set last accessed space
    get tenant_root_url(subdomain: space_b.subdomain)

    get session_switchboard_path

    assert_redirected_to tenant_root_url(subdomain: space_b.subdomain)
  end

  test "GET sessions_switchboard/ redirects to the lobby when user has multiple spaces and their last known accessed space is not found" do
    _space_a, _space_user, user = create_space_with_user()
    space_b = create_space(name: "SpaceB", subdomain: "spaceb")
    space_c = create_space(name: "SpaceC", subdomain: "spacec")
    create_space_user(space: space_b, user: user, role: :owner)
    create_space_user(space: space_c, user: user, role: :owner)

    # first sign and access a space so it's set as the last accessed space
    sign_in(user)
    get tenant_root_url(subdomain: space_b.subdomain)
    space_b.destroy! # now destroy the space so it's not found

    get session_switchboard_path

    assert_redirected_to spaces_url(subdomain: nil)
  end
end

require "test_helper"

class SpacesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    # Temporaryy fix for known issue with devise
    # https://github.com/heartcombo/devise/issues/5794
    Rails.application.reload_routes_unless_loaded
  end

  test "GET spaces/index is successful and displays the correct spaces" do
    user = create_user
    other_user = create_user(email: "other@test.com")

    space_ok = create_space(name: "Space OK")
    space_tombstoned = create_space(name: "Space Tombstoned")
    space_other = create_space(name: "Space Other")

    create_space_user(space: space_ok, user: user, role: :owner)
    create_space_user(space: space_tombstoned, user: nil, email: user.email, role: :tombstoned, tombstoned_at: Time.current)
    create_space_user(space: space_other, user: other_user, role: :standard)

    sign_in(user)

    get spaces_url
    assert_response :success
    assert_match "Space OK", response.body
    refute_match "Space Tombstoned", response.body
    refute_match "Space Other", response.body
  end

  test "GET spaces/new is successful" do
    user = create_user

    sign_in(user)

    get new_space_path

    assert_response :success
    assert_match "Create a new space", response.body
  end

  test "unauthenticated GET spaces/index redirects to configured path" do
    get spaces_url
    assert_redirected_to new_user_session_path
  end

  test "unauthenticated GET spaces/new redirects to configured path" do
    get new_space_url
    assert_redirected_to new_user_session_path
  end
end
require "test_helper"

class SpacesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  include MoGroups::Factories
  include MoGroups::ConfigTestHelpers
  include MoGroups::IntegrationTestHelpers

  def setup
    # Temporaryy fix for known issue with devise
    # https://github.com/heartcombo/devise/issues/5794
    Rails.application.reload_routes_unless_loaded
  end

  #========================================================
  # :index | GET spaces/
  #========================================================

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

  test "GET spaces/index redirects to spaces/new when no spaces exist" do
    user = create_user

    sign_in(user)

    get spaces_url

    assert_redirected_to new_space_path
  end

  test "unauthenticated GET spaces/index redirects to sign in path" do
    get spaces_url
    assert_redirected_to new_user_session_path
  end

  test "GET spaces/index performs authorization and redirects unuauthorized users to root path" do
    user = create_user
    sign_in(user)

    mock_policy(SpacePolicy, actor: user, record: Space, queries: { index?: false })

    get spaces_url

    assert_redirected_to root_path
  end

  #========================================================
  # :new | GET spaces/new
  #========================================================

  test "GET spaces/new is successful" do
    user = create_user

    sign_in(user)

    get new_space_path

    assert_response :success
    assert_match "Create a new space", response.body
  end

  test "GET spaces/new redirects to /spaces when user exceeds allowed space onwership limit" do
    user = create_user

    sign_in(user)

    with_stubbed_config(space_ownership_limit_per_user: 0) do
      get new_space_path
      assert_redirected_to spaces_path
    end
  end

  test "unauthenticated GET spaces/new redirects to sign in path" do
    get new_space_url
    assert_redirected_to new_user_session_path
  end

  test "GET spaces/new performs authorization and redirects unauthorized users to root path" do
    user = create_user
    sign_in(user)

    mock_policy(SpacePolicy, actor: user, record: Space, queries: { new?: false })

    get new_space_url

    assert_redirected_to root_path
  end

  #========================================================
  # :create | POST spaces/
  #========================================================

  test "POST spaces/ is successful and redirects to the tenant root url with valid params" do
    user = create_user

    sign_in(user)

    post spaces_path, params: { space: { name: "Space 1", subdomain: "space1" } }

    assert_redirected_to tenant_root_url(subdomain: "space1")
  end

  test "POST spaces/ renders new with invalid params" do
    user = create_user

    sign_in(user)

    post spaces_path, params: { space: { name: "" } }

    assert_response :success
    assert_match "There was a problem creating your space", response.body
  end

  test "POST spaces/ redirects to /spaces when user exceeds allowed space ownership limit" do
    user = create_user

    sign_in(user)

    with_stubbed_config(space_ownership_limit_per_user: 0) do
      post spaces_path, params: { space: { name: "Space 1" } }

      assert_redirected_to spaces_path
    end
  end

  test "unauthenticated POST spaces/ redirects to sign in path" do
    post spaces_url
    assert_redirected_to new_user_session_path
  end

  test "POST spaces/ performs authorizations and redirects unauthorized users to root path" do
    user = create_user
    sign_in(user)

    mock_policy(SpacePolicy, actor: user, record: Space, queries: { create?: false })

    post spaces_url

    assert_redirected_to root_path
  end
end

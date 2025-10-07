require "test_helper"

class Tenant::Settings::SpaceUsersControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  include MoGroups::IntegrationTestHelpers
  include MoGroups::Factories
  include MoGroups::ConfigTestHelpers

  def setup
    # Temporaryy fix for known issue with devise
    # https://github.com/heartcombo/devise/issues/5794
    Rails.application.reload_routes_unless_loaded
  end

  #========================================================
  # :index | GET tenant/settings/space_users
  #========================================================

  test "GET tenant/settings/space_users is success when user is authorized" do
    space, owner_space_user, user = create_space_with_user(
      user_args: { email: "owner@test.com" },
      space_user_args: { role: :owner }
    )
    fellow_user = create_user(email: "fellow@test.com")
    create_space_user(space: space, user: fellow_user, role: :standard)

    sign_in user

    mock_policy(Tenant::SpaceUserPolicy, actor: owner_space_user, record: SpaceUser, queries: { index?: true })

    within_subdomain(space) do
      get tenant_settings_space_users_path

      assert_response :success
      assert_match "Members of #{space.name}", response.body
      assert_match "fellow@test.com", response.body
      assert_match "owner@test.com", response.body
    end
  end

  test "GET tenant/settings/space_users performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in(user)

    mock_policy(Tenant::SpaceUserPolicy, actor: space_user, record: SpaceUser, queries: { index?: false })

    within_subdomain(space) do
      get tenant_settings_space_users_path
    end

    assert_redirected_to root_path
  end

  test "GET tenant/settings/space_users redirects unauthorized tenant access to root path" do
    space, _space_user, _user = create_space_with_user(space_user_args: { role: :owner })
    other_user = create_user(email: "other@test.com")

    sign_in(other_user)

    within_subdomain(space) do
      get tenant_settings_space_users_path
    end

    assert_redirected_to root_path
  end

  test "unauthenticated GET tenant/settings/space_users redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      get tenant_settings_space_users_path
    end

    assert_redirected_to new_user_session_path
  end


  #========================================================
  # :edit | GET tenant/settings/space_users/:id/edit
  #========================================================

  test "GET tenant/settings/space_users/:id/edit is success when user is authorized" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })
    fellow_user = create_user(email: "fellow@test.com")
    fellow_space_user = create_space_user(space: space, user: fellow_user, role: :standard)

    sign_in user

    mock_policy(Tenant::SpaceUserPolicy, actor: space_user, record: fellow_space_user, queries: { edit?: true })

    within_subdomain(space) do
      get edit_tenant_settings_space_user_path(fellow_space_user)

      assert_response :success
      assert_match "Edit member fellow@test.com", response.body
    end
  end

  test "GET tenant/settings/space_users/:id/edit performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in(user)

    mock_policy(Tenant::SpaceUserPolicy, actor: space_user, record: space_user, queries: { edit?: false })

    within_subdomain(space) do
      get edit_tenant_settings_space_user_path(space_user)
    end

    assert_redirected_to root_path
  end

  test "GET tenant/settings/space_users/:id/edit redirects unauthorized tenant access to root path" do
    space, space_user, _user = create_space_with_user(space_user_args: { role: :standard })
    other_user = create_user(email: "fellow@test.com")

    sign_in(other_user)

    within_subdomain(space) do
      get edit_tenant_settings_space_user_path(space_user)
    end

    assert_redirected_to root_path
  end

  test "unauthenticated GET tenant/settings/space/edit redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      get edit_tenant_settings_space_user_path(1)
    end

    assert_redirected_to new_user_session_path
  end

  #========================================================
  # :update | PATCH tenant/settings/space_settings/:id
  #========================================================

  test "PATCH tenant/settings/space_users/:id is success with valid params" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })
    fellow_user = create_user(email: "fellow@test.com")
    fellow_space_user = create_space_user(space: space, user: fellow_user, role: :standard)

    sign_in user

    mock_policy(Tenant::SpaceUserPolicy, actor: space_user, record: fellow_space_user, queries: { update?: true })

    within_subdomain(space) do
      patch tenant_settings_space_user_path(fellow_space_user), params: { space_user: { role: :admin } }

      assert_redirected_to edit_tenant_settings_space_user_path(fellow_space_user)
      assert fellow_space_user.reload.admin_role?
    end
  end

  test "PATCH tenant/settings/space_users/:id performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in(user)

    mock_policy(Tenant::SpaceUserPolicy, actor: space_user, record: space_user, queries: { update?: false })

    within_subdomain(space) do
      patch tenant_settings_space_user_path(space_user), params: { space_user: { role: :admin } }
    end

    assert_redirected_to root_path
  end

  test "PATCH tenant/settings/space_users/:id redirects unauthorized tenant access to root path" do
    space, space_user, _user = create_space_with_user(space_user_args: { role: :owner })
    other_user = create_user(email: "other@test.com")

    sign_in(other_user)

    within_subdomain(space) do
      patch tenant_settings_space_user_path(space_user), params: { space_user: { role: :admin } }
    end

    assert_redirected_to root_path
  end

  test "unauthenticated PATCH tenant/settings/space/edit redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      patch tenant_settings_space_path(), params: { space: { name: "New Name" } }
    end

    assert_redirected_to new_user_session_path
  end
end

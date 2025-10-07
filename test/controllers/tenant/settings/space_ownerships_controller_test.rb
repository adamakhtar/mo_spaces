require "test_helper"

class Tenant::Settings::SpacesOwnershipsControllerTest < ActionDispatch::IntegrationTest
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
  # :edit | GET tenant/settings/space/edit
  #========================================================

  test "GET tenant/settings/space_ownership/edit is success when user is authorized" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in user

    mock_policy(Tenant::SpaceOwnershipPolicy, actor: space_user, record: space, queries: { edit?: true })

    within_subdomain(space) do
      get edit_tenant_settings_space_ownership_path

      assert_response :success
      assert_match "Change the owner of #{space.name}", response.body
    end
  end

  test "GET tenant/settings/space_ownership/edit performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in(user)

    mock_policy(Tenant::SpaceOwnershipPolicy, actor: space_user, record: space, queries: { edit?: false })

    within_subdomain(space) do
      get edit_tenant_settings_space_ownership_path
    end

    assert_redirected_to root_path
  end

  test "GET tenant/settings/space_ownership/edit redirects unauthorized tenant access to root path" do
    space, _space_user, _user = create_space_with_user(space_user_args: { role: :owner })
    other_user = create_user(email: "other@test.com")

    sign_in(other_user)

    within_subdomain(space) do
      get edit_tenant_settings_space_ownership_path
    end

    assert_redirected_to root_path
  end

  test "unauthenticated GET tenant/settings/space_ownership/edit redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      get edit_tenant_settings_space_ownership_path
    end

    assert_redirected_to new_user_session_path
  end

  #========================================================
  # :update | PATCH tenant/settings/space_ownership/:id
  #========================================================

  test "PATCH tenant/settings/space_ownership is success when user is authorized" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })
    fellow_user = create_user(email: "fellow@test.com")
    fellow_space_user = create_space_user(space: space, user: fellow_user, role: :standard)

    sign_in user

    mock_policy(Tenant::SpaceOwnershipPolicy, actor: space_user, record: space, queries: { update?: true })

    within_subdomain(space) do
      patch tenant_settings_space_ownership_path(), params: { id: fellow_space_user.id }

      assert_redirected_to edit_tenant_settings_space_ownership_path()
      assert fellow_space_user.reload.owner_role?
      assert space_user.reload.admin_role?
    end
  end

  test "PATCH tenant/settings/space_ownership performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in(user)

    mock_policy(Tenant::SpaceOwnershipPolicy, actor: space_user, record: space, queries: { update?: false })

    within_subdomain(space) do
      patch tenant_settings_space_ownership_path(), params: { id: 1 }
    end

    assert_redirected_to root_path
  end

  test "PATCH tenant/settings/space_ownership redirects unauthorized tenant access to root path" do
    space, _space_user, _user = create_space_with_user(space_user_args: { role: :owner })
    other_user = create_user(email: "other@test.com")

    sign_in(other_user)

    within_subdomain(space) do
      patch tenant_settings_space_ownership_path(), params: { id: 1 }
    end

    assert_redirected_to root_path
  end

  test "unauthenticated PATCH tenant/settings/space/edit redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      patch tenant_settings_space_ownership_path(), params: { id: 1 }
    end

    assert_redirected_to new_user_session_path
  end
end

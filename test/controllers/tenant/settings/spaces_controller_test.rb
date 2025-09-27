require "test_helper"

class Tenant::Settings::SpacesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  include MoGroups::IntegrationTestHelpers
  include MoGroups::Factories
  include MoGroups::ConfigTestHelpers

  def setup
    # Temporaryy fix for known issue with devise
    # https://github.com/heartcombo/devise/issues/5794
    Rails.application.reload_routes_unless_loaded
  end

  test "GET tenant/settings/space_settings/:id/edit is success when user is owner" do
    space, _space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in user

    within_subdomain(space) do
      get edit_tenant_settings_space_path(space)

      assert_response :success
      assert_match "Change your space name", response.body
    end
  end

  test "GET tenant/settings/space_settings/:id/edit redirects unauthorized users to root path" do
    space, _space_user, user = create_space_with_user(space_user_args: { role: :standard })

    sign_in user

    within_subdomain(space) do
      get edit_tenant_settings_space_path(space)

      assert_redirected_to root_path
    end
  end

  test "unauthenticated GET tenant/settings/space/edit redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      get edit_tenant_settings_space_path
    end

    assert_redirected_to new_user_session_path
  end
end

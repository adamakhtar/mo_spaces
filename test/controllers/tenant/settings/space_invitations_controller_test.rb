require "test_helper"

class Tenant::Settings::SpaceInvitationsControllerTest < ActionDispatch::IntegrationTest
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
  # :index | GET tenant/settings/space_user_invitations
  #========================================================

  test "GET tenant/settings/space_user_invitations is success when user is authorized" do
    space, space_user, user = create_space_with_user(
      user_args: { email: "owner@test.com" },
      space_user_args: { role: :owner }
    )
    create_space_invitation(space: space, inviter: space_user, email: "fellow@test.com")

    sign_in user

    mock_policy(Tenant::SpaceInvitationPolicy, actor: space_user, record: SpaceInvitation, queries: { index?: true })

    within_subdomain(space) do
      get tenant_settings_space_invitations_path

      assert_response :success
      assert_match "Invite more users to #{space.name}", response.body
      assert_match "fellow@test.com", response.body
    end
  end

  test "GET tenant/settings/space_user_invitations performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in(user)

    mock_policy(Tenant::SpaceInvitationPolicy, actor: space_user, record: SpaceInvitation, queries: { index?: false })

    within_subdomain(space) do
      get tenant_settings_space_invitations_path
    end

    assert_redirected_to root_path
  end

  test "unauthenticated GET tenant/settings/space_users redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      get tenant_settings_space_invitations_path
    end

    assert_redirected_to new_user_session_path
  end


  #========================================================
  # :create | POST tenant/settings/space_invitations
  #========================================================

  test "POST tenant/settings/space_invitations is success when valid params and user is authorized" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in user

    mock_policy(Tenant::SpaceInvitationPolicy, actor: space_user, record: SpaceInvitation, queries: { create?: true })

    within_subdomain(space) do
      post tenant_settings_space_invitations_path, params: { space_invitation: { email: "invitee@test.com", role: :standard } }

      assert_redirected_to tenant_settings_space_invitations_path
      assert_match "Invitation sent to invitee@test.com.", flash[:notice]
      assert_enqueued_email_with SpaceInvitationMailer, :email, params: { space_invitation: SpaceInvitation.last }
    end
  end

  test "POST tenant/settings/space_invitations shows error when invalid params" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in user

    mock_policy(Tenant::SpaceInvitationPolicy, actor: space_user, record: SpaceInvitation, queries: { create?: true })

    within_subdomain(space) do
      post tenant_settings_space_invitations_path, params: { space_invitation: { email: "", role: :standard } }

      assert_redirected_to tenant_settings_space_invitations_path
      assert_match "There was a problem", flash[:alert]
    end
  end

  test "POST tenant/settings/space_invitations performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in user

    mock_policy(Tenant::SpaceInvitationPolicy, actor: space_user, record: SpaceInvitation, queries: { create?: false })

    within_subdomain(space) do
      post tenant_settings_space_invitations_path, params: { space_invitation: { email: "invitee@test.com", role: :standard } }
    end

    assert_redirected_to root_path
  end

  test "unauthenticated POST tenant/settings/space_invitations redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      post tenant_settings_space_invitations_path, params: { space_invitation: { email: "invitee@test.com", role: :standard } }
    end

    assert_redirected_to new_user_session_path
  end

  #========================================================
  # :destroy | DELETE tenant/settings/space_invitations/:id
  #========================================================

  test "DELETE tenant/settings/space_invitations/:id is success when valid params and user is authorized" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })
    space_invitation = create_space_invitation(space: space, inviter: space_user, email: "invitee@test.com")

    sign_in user

    mock_policy(Tenant::SpaceInvitationPolicy, actor: space_user, record: space_invitation, queries: { destroy?: true })

    within_subdomain(space) do
      assert_difference -> { space.space_invitations.count }, -1 do
        delete tenant_settings_space_invitation_path(space_invitation)

        assert_redirected_to tenant_settings_space_invitations_path
        assert_match "Invitation to invitee@test.com has been withdrawn.", flash[:notice]
      end
    end
  end

  test "DELETE tenant/settings/space_invitations/:id 404s when invitation is not found" do
    space, _space_user, user = create_space_with_user(space_user_args: { role: :owner })

    sign_in user

    within_subdomain(space) do
      delete tenant_settings_space_invitation_path(id: 999999)

      assert_response :not_found
    end
  end

  test "DELETE tenant/settings/space_invitations/:id performs authorization and redirects unauthorized users to root path" do
    space, space_user, user = create_space_with_user(space_user_args: { role: :owner })
    space_invitation = create_space_invitation(space: space, inviter: space_user, email: "invitee@test.com")

    sign_in user

    mock_policy(Tenant::SpaceInvitationPolicy, actor: space_user, record: space_invitation, queries: { destroy?: false })

    within_subdomain(space) do
      delete tenant_settings_space_invitation_path(space_invitation)
    end

    assert_redirected_to root_path
  end

  test "unauthenticated DELETE tenant/settings/space_invitations/:id redirects to sign in path" do
    space = create_space

    within_subdomain(space) do
      delete tenant_settings_space_invitation_path(1)
    end

    assert_redirected_to new_user_session_path
  end
end

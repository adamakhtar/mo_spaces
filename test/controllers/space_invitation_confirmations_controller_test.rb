require "test_helper"

class SpaceInvitationConfirmationsControllerTest < ActionDispatch::IntegrationTest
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
  # :show | GET space_invitation_confirmations
  #========================================================

  test "GET space_invitation_confirmation when valid token is provided in params it is success and stores the token in the session for later use" do
    space, owner_space_user, _owner = create_space_with_user(
      user_args: { email: "test@test.com" },
      space_user_args: { role: :owner }
    )
    invitee = create_user(email: "invitee@test.com")
    space_invitation = create_space_invitation(space: space, email: invitee.email, inviter: owner_space_user)

    get space_invitation_confirmation_path(token: space_invitation.token)


    assert_response :success
    assert_match "test@test.com has invited you to join #{space.name}", response.body
    assert_match "To accept the invitation, please sign in or register.", response.body
    assert_match space_invitation.token, session[:space_invitation_token]
  end

  test "GET space_invitation_confirmation/ when valid token is stored in the session is success" do
    space, owner_space_user, _owner = create_space_with_user(
      user_args: { email: "test@test.com" },
      space_user_args: { role: :owner }
    )
    invitee = create_user(email: "invitee@test.com")
    space_invitation = create_space_invitation(space: space, email: invitee.email, inviter: owner_space_user)

    # make request with token in params. Action will store token in session.
    get space_invitation_confirmation_path(token: space_invitation.token)
    # make request again but without token in params. Action will use token in session.
    get space_invitation_confirmation_path()

    assert_response :success
    assert_match "test@test.com has invited you to join #{space.name}", response.body
    assert_match "To accept the invitation, please sign in or register.", response.body
    assert_match space_invitation.token, session[:space_invitation_token]
  end

  test "GET space_invitation_confirmation when valid token and current user is intended recipient is success" do
    space, owner_space_user, _owner = create_space_with_user(
      user_args: { email: "test@test.com" },
      space_user_args: { role: :owner }
    )
    invitee = create_user(email: "invitee@test.com")
    space_invitation = create_space_invitation(space: space, email: invitee.email, inviter: owner_space_user)

    sign_in(invitee)
    get space_invitation_confirmation_path(token: space_invitation.token)


    assert_response :success
    assert_match "Accept and join", response.body
  end

  test "GET space_invitation_confirmation when valid token and current user is not intended recipient it denies access and revokes the invitation" do
    space, owner_space_user, _owner = create_space_with_user(
      user_args: { email: "test@test.com" },
      space_user_args: { role: :owner }
    )
    invitee = create_user(email: "invitee@test.com")
    space_invitation = create_space_invitation(space: space, email: "somebody@else.com", inviter: owner_space_user)

    sign_in(invitee)
    get space_invitation_confirmation_path(token: space_invitation.token)

    assert_redirected_to root_path
    assert_equal "Invitation no longer exists. Please contact the person who invited you to get a new invitation.", flash[:alert]
    refute session[:space_invitation_token].present?
    refute SpaceInvitation.exists?(space_invitation.id)
  end

  test "GET space_invitation_confirmation when expired token it denies access and revokes the invitation" do
    space, owner_space_user, _owner = create_space_with_user(
      user_args: { email: "test@test.com" },
      space_user_args: { role: :owner }
    )
    invitee = create_user(email: "invitee@test.com")
    space_invitation = create_space_invitation(space: space, email: invitee.email, inviter: owner_space_user)
    space_invitation.update(expires_at: 1.day.ago)

    get space_invitation_confirmation_path(token: space_invitation.token)

    assert_redirected_to root_path
    assert_equal "Invitation no longer exists. Please contact the person who invited you to get a new invitation.", flash[:alert]
    refute session[:space_invitation_token].present?
    refute SpaceInvitation.exists?(space_invitation.id)
  end

  test "GET space_invitation_confirmation when token not found it denies access" do
    get space_invitation_confirmation_path(token: "non_existent_token")

    assert_redirected_to root_path
    assert_equal "Invitation no longer exists. Please contact the person who invited you to get a new invitation.", flash[:alert]
    refute session[:space_invitation_token].present?
  end
end

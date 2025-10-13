class SpaceInvitationConfirmationsController < ApplicationController
  before_action :load_and_require_space_and_invitation, only: :show

  def show
    set_session(@space_invitation.token)

    if !@space_invitation.active? || current_user_is_not_intended_recipient?(@space_invitation)
      clear_session
      withdraw_invitation
      redirect_invalid_invitation_access
    end
  end


  def create
  end

  private

  def load_and_require_space_and_invitation
    token = session[:space_invitation_token] || params[:token]
    @space = Space.find_by_invitation_token(token)
    @space_invitation = @space.find_space_invitation_by_token(token)

  rescue ActiveRecord::RecordNotFound
    clear_session
    redirect_invalid_invitation_access
  end

  # if the user is logged in at this point ensure they are the intended recipient and not stealing
  # someone else's invite link to gain unauthorized access to the space
  def current_user_is_not_intended_recipient?(space_invitation)
    Current.user && !space_invitation.is_for?(Current.user.email)
  end

  def redirect_invalid_invitation_access
    redirect_to root_path, alert: "Invitation no longer exists. Please contact the person who invited you to get a new invitation."
  end

  def withdraw_invitation
    @space.withdraw_invitation(space_invitation_id: @space_invitation.id) if @space_invitation.present?
  end

  def clear_session
    session.delete(:space_invitation_token)
  end

  def set_session(token)
    session.store(:space_invitation_token, token)
  end
end

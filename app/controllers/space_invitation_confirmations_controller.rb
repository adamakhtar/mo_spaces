class SpaceInvitationConfirmationsController < ApplicationController
  before_action :load_and_require_space_and_invitation, only: :show

  def show
    set_session(@space_invitation.token)

    if invalid_invitation?
      clear_session
      withdraw_invitation
      return redirect_invalid_invitation_access
    end

    Current.user.present? ? redirect_to(spaces_path) : render(:show)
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

  def invalid_invitation?
    !@space_invitation.active?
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

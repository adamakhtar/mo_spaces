class Tenant::Settings::SpaceInvitationsController < Tenant::BaseController
  def index
    authorize [ :tenant, SpaceInvitation ]
    @space = Current.space
    @space_invitations = Current.space.all_space_invitations
  end

  def create
    authorize [ :tenant, SpaceInvitation ]
    result = Current.space.invite_user(
      **space_invitation_params.merge(inviter: Current.space_user)
    )
    space_invitation = result[:space_invitation]

    if result[:success]
      SpaceInvitationMailer.with(space_invitation:).email.deliver_later
      flash[:notice] = "Invitation sent to #{space_invitation.email}."
    else
      flash[:alert] = "There was a problem. #{space_invitation.errors.full_messages.to_sentence}"
    end

    redirect_to tenant_settings_space_invitations_path
  end

  def destroy
    space_invitation = Current.space.find_space_invitation(params[:id])
    authorize [ :tenant, space_invitation ]
    result = Current.space.withdraw_invitation(space_invitation_id: space_invitation.id)

    if result[:success]
      flash[:notice] = "Invitation to #{space_invitation.email} has been withdrawn."
    else
      flash[:alert] = "There was a problem withdrawing the invitation to #{space_invitation.email}. #{space_invitation.errors.full_messages.to_sentence}"
    end

    redirect_to tenant_settings_space_invitations_path
  end

  protected

  def space_invitation_params
    params.require(:space_invitation).permit(:email, :role).to_h.symbolize_keys
  end
end

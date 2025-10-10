class SpaceInvitationMailer < ApplicationMailer
  default from: "please-change-me-at-space-invitation-mailer@example.com"

  def email
    @space_invitation = params[:space_invitation]
    @space = space_invitation.space
    @inviter = space_invitation.inviter

    mail(to: @invitee.email, subject: "Invitation to join #{@space.name}")
  end
end

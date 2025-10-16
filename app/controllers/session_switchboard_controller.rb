class SessionSwitchboardController < ApplicationController
  before_action :authenticate_user!

  def redirect
    # always redirect to the lobby area if there is a pending invitation so user can choose to accept
    redirect_to(spaces_url(subdomain: false), allow_other_host: true) and return if session[:space_invitation_token].present?

    spaces = Space.all_for_user(user: Current.user)

    # if user has no spaces, redirect to the new space page
    redirect_to(new_space_url(subdomain: false), allow_other_host: true) and return if spaces.empty?

    # if user has one space take them directly to the dashboard
    redirect_to(tenant_root_url(subdomain: spaces.first.subdomain), allow_other_host: true) and return if spaces.one?

    # if user has multiple spaces redirect them to the last one they accessed if known
    if session[:last_accessed_space_id] && space = spaces.find { |s| s.id == session[:last_accessed_space_id] }
      redirect_to(tenant_root_url(subdomain: space.subdomain), allow_other_host: true) and return
    else
      session.delete(:last_accessed_space_id)
    end

    # otherwise redirect to the lobby so they can choose
    redirect_to(spaces_url(subdomain: false), allow_other_host: true) and return
  end
end

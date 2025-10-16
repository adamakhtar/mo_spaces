class SessionSwitchboardController < ApplicationController
  before_action :authenticate_user!

  def redirect
    redirect_to determine_redirect_url, allow_other_host: true
  end

  private

  def determine_redirect_url
    # always redirect to the lobby area if there is a pending invitation so user can choose to accept
    return spaces_url(subdomain: false) if pending_invitation?

    spaces = Space.all_for_user(user: Current.user)

    case spaces.size
    when 0
      # if user has no spaces, redirect to the new space page
      new_space_url(subdomain: false)
    when 1
      # if user has one space take them directly to its dashboard
      tenant_root_url(subdomain: spaces.first.subdomain)
    else
      # if user has multiple spaces redirect them to the last one they accessed if known
      # or to the lobby so they can choose one
      last_accessed_space_url(spaces) || spaces_url(subdomain: false)
    end
  end

  def pending_invitation?
    session[:space_invitation_token].present?
  end

  def last_accessed_space_url(spaces)
    last_accessed_space = find_last_accessed_space(spaces)

    if last_accessed_space
      tenant_root_url(subdomain: last_accessed_space.subdomain)
    else
      session.delete(:last_accessed_space_id)
      nil
    end
  end

  def find_last_accessed_space(spaces)
    return nil unless session[:last_accessed_space_id]

    spaces.find { |space| space.id == session[:last_accessed_space_id] }
  end
end

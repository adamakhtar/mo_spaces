class Tenant::BaseController < ApplicationController
  before_action :authenticate_user!
  before_action :load_space_user_and_space!
  before_action :authorize_space!
  before_action :track_last_accessed_space
  after_action :verify_authorized

  rescue_from Pundit::NotAuthorizedError, with: :rescue_pundit_not_authorized_error

  private

  def load_space_user_and_space!
    Current.space_user = Current.user.space_users.includes(:space).find_by!(space: { subdomain: request.subdomain })
    Current.space = Current.space_user.space

  rescue ActiveRecord::RecordNotFound => e
    raise Pundit::NotAuthorizedError, "Unauthorized access to tenant #{request.subdomain}. #{e.model} for user #{Current.user.id} not found"
  end

  def authorize_space!
    authorize [ :tenant, Current.space ], :show?
  end

  def pundit_user
    Current.space_user
  end

  def track_last_accessed_space
    session[:last_accessed_space_id] = Current.space.id
  end

  def rescue_pundit_not_authorized_error(exception)
    flash[:alert] = "You are not authorized to access this page."

    if exception.record.is_a?(Space) && exception.query == :show?
      # a user who can't view a space at all gets kicked out of the tenant area and to the root path
      redirect_to root_url(subdomain: false)
    else
      # otherwise they can go back to the previous page (which could be within the tenant area)
      redirect_back_or_to root_path
    end
  end
end

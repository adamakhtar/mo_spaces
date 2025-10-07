class SpacesController < ApplicationController
  before_action :authenticate_user!
  before_action :enforce_maximum_space_ownership_limit, only: [ :new, :create ]

  def index
    authorize Space

    @spaces = Space.all_for_user(user: Current.user)
    @can_own_more_spaces = !Space.ownership_limit_reached_for_user?(user: Current.user)

    if @spaces.any?
      render :index
    else
      redirect_to new_space_path
    end
  end

  def new
    authorize Space
    @space = Space.new
  end

  def create
    authorize Space
    result = Space.create_with_owner(user: Current.user, attributes: space_params)

    @space = result[:space]
    @space_user = result[:space_user]
    if result[:success]
      redirect_to tenant_root_url(subdomain: @space.subdomain), allow_other_host: true
    else
      render :new
    end
  end

  private

  def enforce_maximum_space_ownership_limit
    return unless Space.ownership_limit_reached_for_user?(user: Current.user)
    redirect_to spaces_path, alert: "You are not permitted to do that."
  end

  def space_params
    params.require(:space).permit(:name, :subdomain)
  end
end

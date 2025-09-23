class SpacesController < ApplicationController
  before_action :authenticate_user!

  def index
    @spaces = Space.all_for_user(user: Current.user)

    if @spaces.any?
      render :index
    else
      redirect_to new_space_path
    end
  end

  def new
    @space = Space.new
  end

  def create
    result = Space.create_with_owner(user: Current.user, attributes: space_params)

    @space = result[:space]
    @space_user = result[:space_user]
    if result[:success]
      redirect_to MoGroups.config.access_space_path
    else
      render :new
    end
  end

  private

  def space_params
    params.require(:space).permit(:name)
  end
end

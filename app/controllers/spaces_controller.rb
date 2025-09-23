class SpacesController < ApplicationController
  before_action :authenticate_user!

  def index
    @spaces = Space.all_for_user(user: Current.user)
  end

  def new
    @space = Space.new
  end
end
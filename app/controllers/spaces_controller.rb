class SpacesController < ApplicationController
  def index
    @spaces = Space.all_for_user(user: Current.user)
  end
end
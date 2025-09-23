class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    render body: "Dashboard"
  end
end
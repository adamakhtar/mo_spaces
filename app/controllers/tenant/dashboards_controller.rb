class Tenant::DashboardsController < Tenant::BaseController
  def show
    @space = Current.space
  end
end

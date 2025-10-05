class Tenant::Settings::SpacesController < Tenant::BaseController
  def edit
    @space = Current.space

    authorize [ :tenant, @space ]
  end
end

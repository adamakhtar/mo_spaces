class Tenant::Settings::SpacesController < Tenant::BaseController
  def edit
    @space = Current.space

    authorize [ :tenant, @space ]
  end

  def update
    @space = Current.space
    authorize [ :tenant, @space ]

    result = @space.update_settings(**space_params)

    if result[:success]
      redirect_to edit_tenant_settings_space_path(), notice: "Settings updated successfully."
    else
      render :edit
    end
  end

  private

  def space_params
    params.require(:space).permit(:name).to_h.symbolize_keys
  end
end

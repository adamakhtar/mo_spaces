class Tenant::Settings::SpaceUsersController < Tenant::BaseController
  def index
    @space = Current.space
    authorize [ :tenant, SpaceUser ]

    @space_users = Current.space.all_space_users
  end

  def edit
    @space = Current.space
    @space_user = @space.find_space_user(params[:id])

    authorize [ :tenant, @space_user ]
  end

  def update
    @space = Current.space
    @space_user = @space.find_space_user(params[:id])

    authorize [ :tenant, @space_user ]

    result = @space.change_role(space_user_id: @space_user.id, role: params[:space_user][:role])

    if result[:success]
      redirect_to edit_tenant_settings_space_user_path(@space_user), notice: "Settings updated successfully."
    else
      render :edit
    end
  end
end

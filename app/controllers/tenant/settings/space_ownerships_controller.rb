class Tenant::Settings::SpaceOwnershipsController < Tenant::BaseController
  def edit
    @space = Current.space
    @space_owner = @space.find_owner
    @owner_options = @space.all_space_users_excluding_owner

    authorize @space, policy_class: Tenant::SpaceOwnershipPolicy
  end

  def update
    @space = Current.space
    authorize @space, policy_class: Tenant::SpaceOwnershipPolicy

    result = @space.change_owner(to_space_user_id: params[:id])

    if result[:success]
      @new_space_owner = result[:new_owner]
      redirect_to edit_tenant_settings_space_ownership_path, notice: "#{@new_space_owner.email} is now the owner of the space."
    else
      @space_owner = @space.find_owner
      @owner_options = @space.all_space_users_excluding_owner
      render :edit, alert: result[:error_message]
    end
  end
end

module MoGroups::Factories
  def create_space(attrs = {})
    ::Space.create!(valid_space_attributes(attrs))
  end

  def create_user(attrs = {})
    ::User.create!(valid_user_attributes(attrs))
  end

  def create_space_user(space:, user:, role:, tombstoned_at: nil, email: nil)
    ::SpaceUser.create!(space: space, user: user, role: role, tombstoned_at: tombstoned_at, email: email)
  end

  def create_space_with_user(space_args: {}, user_args: {}, space_user_args: {})
    user = create_user(user_args)
    space = create_space(space_args)
    space_user = create_space_user(**valid_space_user_attributes(user: user, space: space, **space_user_args))

    [ space, space_user, user ]
  end

  def create_space_invitation(attrs = {})
    ::SpaceInvitation.create!(valid_space_invitation_attributes(attrs))
  end

  def valid_space_attributes(attrs = {})
    subdomain = attrs.delete(:subdomain) || generate_space_subdomain
    {
      name: "Space Inc",
      subdomain:
    }.merge(attrs)
  end

  def valid_user_attributes(attrs = {})
    {
      email: "test@test.com",
      password: "password"
    }.merge(attrs)
  end

  def valid_space_user_attributes(attrs = {})
    {
      role: :standard
    }.merge(attrs)
  end

  def valid_space_invitation_attributes(attrs = {})
    {
      email: "invitee@test.com",
      role: :standard
    }.merge(attrs)
  end

  private

  def generate_space_subdomain
    @unique_space_subdomain_id ||= 1
    subdomain = "space#{@unique_space_subdomain_id}"
    @unique_space_subdomain_id += 1

    subdomain
  end
end

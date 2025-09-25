module MoGroups::Factories
  def create_space(attrs={})
    ::Space.create!(valid_space_attributes(attrs))
  end

  def create_user(attrs={})
    ::User.create!(valid_user_attributes(attrs))
  end

  def create_space_user(space:, user:, role:, tombstoned_at: nil, email: nil)
    ::SpaceUser.create!(space: space, user: user, role: role, tombstoned_at: tombstoned_at, email: email)
  end

  def valid_space_attributes(attrs={})
    subdomain = attrs.delete(:subdomain) || generate_space_subdomain
    {
      name: "Space Inc",
      subdomain:
    }.merge(attrs)
  end

  def valid_user_attributes(attrs={})
    {
      email: "test@test.com",
      password: "password"
    }.merge(attrs)
  end

  private

  def generate_space_subdomain
    @unique_space_subdomain_id ||= 1
    subdomain = "Space #{@unique_space_subdomain_id.to_s}"
    @unique_space_subdomain_id += 1

    subdomain
  end
end
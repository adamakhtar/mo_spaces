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
    {
      name: "Space 1"
    }.merge(attrs)
  end

  def valid_user_attributes(attrs={})
    {
      email: "test@test.com",
      password: "password"
    }.merge(attrs)
  end
end
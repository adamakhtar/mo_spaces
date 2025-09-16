module Factories
  def create_space()
    ::Space.create!()
  end

  def create_user(attrs={})
    ::User.create!(valid_user_attributes(attrs))
  end

  def create_space_user(space:, user:, role:, tombstoned_at: nil, email: nil)
    ::SpaceUser.create!(space: space, user: user, role: role, tombstoned_at: tombstoned_at, email: email)
  end

  def valid_user_attributes(attrs={})
    {
      email: "test@test.com"
    }.merge(attrs)
  end
end
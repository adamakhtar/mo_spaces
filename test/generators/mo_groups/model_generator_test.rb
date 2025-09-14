require "test_helper"
require "rails/generators/test_case"
require "generators/mo_groups/model/model_generator"

class MoGroups::Generators::ModelGeneratorTest < Rails::Generators::TestCase
  tests MoGroups::Generators::ModelGenerator
  destination TestPaths.tmp_path.join("model_generator_test")
  setup :prepare_destination

  test "generator with no options creates all files" do
    run_generator

    # Check models are created
    assert_file "app/models/user.rb" do |content|
      assert_match(/class User < ApplicationRecord/, content)
    end

    assert_file "app/models/group.rb" do |content|
      assert_match(/class Group < ApplicationRecord/, content)
    end

    assert_file "app/models/group_user.rb" do |content|
      assert_match(/class GroupUser < ApplicationRecord/, content)
    end

    assert_file "app/models/group_invitation.rb" do |content|
      assert_match(/class GroupInvitation < ApplicationRecord/, content)
    end

    # Check migrations are created
    assert_migration "db/migrate/create_users.rb" do |content|
      assert_match(/create_table :users/, content)
      assert_match(/t\.string :email, null: false/, content)
      assert_match(/add_index :users, :email, unique: true/, content)
    end

    assert_migration "db/migrate/create_groups.rb" do |content|
      assert_match(/create_table :groups/, content)
    end

    assert_migration "db/migrate/create_group_users.rb" do |content|
      assert_match(/create_table :group_users/, content)
      assert_match(/t\.references :user/, content)
      assert_match(/t\.references :group/, content)
      assert_match(/t\.string :role, null: false, default: 'regular'/, content)
    end

    assert_migration "db/migrate/create_group_invitations.rb" do |content|
      assert_match(/create_table :group_invitations/, content)
      assert_match(/t\.references :inviter/, content)
      assert_match(/t\.string :token, null: false/, content)
      assert_match(/add_index :group_invitations, :token, unique: true/, content)
    end
  end

  test "generator with custom options creates files with custom names" do
    run_generator %w[--group=Team --user=Member --group_user=TeamMember]

    # Check models with custom names
    assert_file "app/models/member.rb" do |content|
      assert_match(/class Member < ApplicationRecord/, content)
    end

    assert_file "app/models/team.rb" do |content|
      assert_match(/class Team < ApplicationRecord/, content)
    end

    assert_file "app/models/team_member.rb" do |content|
      assert_match(/class TeamMember < ApplicationRecord/, content)
    end

    assert_file "app/models/team_invitation.rb" do |content|
      assert_match(/class TeamInvitation < ApplicationRecord/, content)
    end

    # Check migrations with custom table names
    assert_migration "db/migrate/create_members.rb", /create_table :members/
    assert_migration "db/migrate/create_teams.rb", /create_table :teams/
    assert_migration "db/migrate/create_team_members.rb", /create_table :team_members/
    assert_migration "db/migrate/create_team_invitations.rb", /create_table :team_invitations/
  end

  test "does not create user model if it already exists" do
    # Create existing user model
    FileUtils.mkdir_p(File.join(destination_root, "app/models"))
    File.write(File.join(destination_root, "app/models/user.rb"), "class User < ApplicationRecord\n  # existing content\nend")

    run_generator

    # User model should not be overwritten
    assert_file "app/models/user.rb" do |content|
      assert_match(/# existing content/, content)
    end

    # User migration should not be created
    assert_no_migration "db/migrate/create_users.rb"
  end

  test "does not create group model if it already exists" do
    # Create existing group model
    FileUtils.mkdir_p(File.join(destination_root, "app/models"))
    File.write(File.join(destination_root, "app/models/group.rb"), "class Group < ApplicationRecord\n  # existing content\nend")

    run_generator

    # Group model should not be overwritten
    assert_file "app/models/group.rb" do |content|
      assert_match(/# existing content/, content)
    end

    # Group migration should not be created
    assert_no_migration "db/migrate/create_groups.rb"
  end
end
require "test_helper"
require "rails/generators/test_case"
require "generators/mo_groups/migrations/migrations_generator"

class MoGroups::Generators::MigrationsGeneratorTest < Rails::Generators::TestCase
  tests MoGroups::Generators::MigrationsGenerator
  destination TestPaths.tmp_path.join("migrations_generator_test")
  setup :prepare_destination

  test "generator creates all migrations" do
    run_generator

    # Check migrations are created
    assert_migration "db/migrate/create_users.rb" do |content|
      assert_match(/create_table :users/, content)
      assert_match(/t\.string :email, null: false/, content)
      assert_match(/add_index :users, :email, unique: true/, content)
    end

    assert_migration "db/migrate/create_spaces.rb" do |content|
      assert_match(/create_table :spaces/, content)
    end

    assert_migration "db/migrate/create_space_users.rb" do |content|
      assert_match(/create_table :space_users/, content)
      assert_match(/t\.references :user/, content)
      assert_match(/t\.references :space/, content)
      assert_match(/t\.string :role, null: false, default: 'regular'/, content)
    end

    assert_migration "db/migrate/create_space_invitations.rb" do |content|
      assert_match(/create_table :space_invitations/, content)
      assert_match(/t\.references :inviter/, content)
      assert_match(/t\.string :token, null: false/, content)
      assert_match(/add_index :space_invitations, :token, unique: true/, content)
    end
  end
end
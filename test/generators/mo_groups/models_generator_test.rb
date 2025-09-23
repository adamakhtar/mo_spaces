require "test_helper"
require "rails/generators/test_case"
require "generators/mo_groups/models/models_generator"

class MoGroups::Generators::ModelsGeneratorTest < Rails::Generators::TestCase
  tests MoGroups::Generators::ModelsGenerator
  destination TestPaths.tmp_path.join("models_generator_test")
  setup :prepare_destination

  def setup
    create_dummy_user_model
  end

  test "generator creates all models" do
    run_generator

    # check User model updated
    assert_file "app/models/user.rb" do |content|
      assert_match(/has_many :spaces/, content)
    end

    # Check models are created
    assert_file "app/models/space.rb" do |content|
      assert_match(/class Space < ApplicationRecord/, content)
    end

    assert_file "app/models/space_user.rb" do |content|
      assert_match(/class SpaceUser < ApplicationRecord/, content)
    end

    assert_file "app/models/space_invitation.rb" do |content|
      assert_match(/class SpaceInvitation < ApplicationRecord/, content)
    end
  end

  # setup the User model that the user generated with Devise before running this generator
  def create_dummy_user_model
    models_path = destination_root.join("app/models")
    FileUtils.mkdir_p(models_path)
    File.open(models_path.join("user.rb"), "w") do |f|
      f.write <<~RUBY
      class User < ActiveRecord
      end
      RUBY
    end
  end
end
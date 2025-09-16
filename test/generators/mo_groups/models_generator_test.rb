require "test_helper"
require "rails/generators/test_case"
require "generators/mo_groups/models/models_generator"

class MoGroups::Generators::ModelsGeneratorTest < Rails::Generators::TestCase
  tests MoGroups::Generators::ModelsGenerator
  destination TestPaths.tmp_path.join("models_generator_test")
  setup :prepare_destination

  test "generator creates all models" do
    run_generator

    # Check models are created
    assert_file "app/models/user.rb" do |content|
      assert_match(/class User < ApplicationRecord/, content)
    end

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
end
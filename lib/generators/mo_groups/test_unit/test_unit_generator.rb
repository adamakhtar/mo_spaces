require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class TestUnitGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../test", __dir__)

      def generate_tests
        directory "helpers/mo_groups", "test/helpers/mo_groups"
        # modify to require test helper files
        append_to_file("test/test_helper.rb") do
          <<~RUBY
            require_relative "helpers/mo_groups/factories.rb"
            require_relative "helpers/mo_groups/config_test_helpers.rb"
            require_relative "helpers/mo_groups/integration_test_helpers.rb"
          RUBY
        end

        directory "models", "test/models"
        directory "controllers", "test/controllers"
      end
    end
  end
end

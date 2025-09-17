require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class TestUnitGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../test", __dir__)

      def generate_tests
        copy_file "helpers/factories.rb", "test/helpers/factories.rb"

        directory "models", "test/models"
        directory "controllers", "test/controllers"
      end
    end
  end
end

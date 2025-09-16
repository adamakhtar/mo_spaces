require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class TestsGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def generate_tests
        tests_path = Pathname.new(destination_root).join("test")
        template "helpers/factories.rb", tests_path.join("helpers/factories.rb")

        directory "models", tests_path.join("models")
        directory "controllers", tests_path.join("controllers")
      end
    end
  end
end

require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class TestsGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def generate_tests
        tests_path = Pathname.new(destination_root).join("test")
        template "helpers/fixtures.rb", tests_path.join("helpers/fixtures.rb")
        directory "models", tests_path.join("models")
      end
    end
  end
end

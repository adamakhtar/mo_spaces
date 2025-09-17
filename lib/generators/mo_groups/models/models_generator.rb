require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ModelsGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../app", __dir__)

      def generate_models
        directory "models", "app/models"
      end
    end
  end
end

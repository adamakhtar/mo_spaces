require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ControllersGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../app", __dir__)

      def generate_controllers
        directory "controllers", "app/controllers")
      end

      def add_routes
        route "resources :spaces, only: [:index]"
      end
    end
  end
end

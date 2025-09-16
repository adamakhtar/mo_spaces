require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ControllersGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def generate_controllers
        controllers_path = Pathname.new(destination_root).join("app/controllers")
        template "spaces_controller.rb", controllers_path.join("spaces_controller.rb"), force: true
      end

      def add_routes
        route "resources :spaces, only: [:index]"
      end
    end
  end
end

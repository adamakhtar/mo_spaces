require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ControllersGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../app", __dir__)

      def modify_application_controller
        inject_into_class "app/controllers/application_controller.rb", "ApplicationController" do
          code = <<-RUBY
            before_action :set_current

            private

            def set_current
              Current.user = current_user
            end
          RUBY

          indent_each_line(code, tabs: 1)
        end
      end

      def generate_controllers
        directory "controllers", "app/controllers"
      end

      def add_routes
        route "resources :spaces, only: [:index, :new, :create]"
      end

      private

      def indent_each_line(str, tabs:)
        indetation = "\t" * tabs
        lines = str.split("\n")
        lines.map { |line| "#{indetation}#{line}" }.join("\n")
      end
    end
  end
end

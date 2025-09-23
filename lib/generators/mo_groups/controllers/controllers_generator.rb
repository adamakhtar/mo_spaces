require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ControllersGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../app", __dir__)

      def modify_application_controller
        inject_into_class "app/controllers/application_controller.rb", "ApplicationController" do
          <<-RUBY
  before_action :set_current

  private

  def set_current
    Current.user = current_user
  end
          RUBY
        end
      end

      def generate_controllers
        directory "controllers", "app/controllers"
      end

      def add_routes
        route "resources :spaces, only: [:index]"
      end
    end
  end
end

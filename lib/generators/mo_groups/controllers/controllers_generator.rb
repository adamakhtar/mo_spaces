require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ControllersGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../app", __dir__)

      def modify_application_controller
        inject_into_class "app/controllers/application_controller.rb", "ApplicationController" do
          code = <<-RUBY
            rescue_from Pundit::NotAuthorizedError, with: :rescue_pundit_not_authorized_error

            alias_method :authenticate_user!, :original_devise_authenticate_user!

            def authenticate_user!
              original_devise_authenticate_user!
              Current.user = current_user
            end

            protected

            def rescue_pundit_not_authorized_error(exception)
              flash[:alert] = "You are not authorized to access this page."
              redirect_to root_path
            end
          RUBY

          indent_each_line(code, tabs: 1)
        end
      end

      def generate_controllers
        directory "controllers", "app/controllers"
      end

      def add_routes
        routes = <<~RUBY
          resources :spaces, only: [:index, :new, :create]

          constraints subdomain: MoGroups.config.subdomain_regex do
            namespace :tenant do
              root "dashboards#show"
              namespace :settings do
                resource :space, only: [:edit, :update]
                resources :space_invitations, only: [:index, :create, :destroy]
                resources :space_users, only: [:index, :edit, :update]
                resource :space_ownership, only: [:edit, :update]
              end
            end
          end
        RUBY

        insert_into_file "config/routes.rb", indent_each_line(routes, tabs: 1), after: "Rails.application.routes.draw do\n"
      end

      def copy_policies
        directory "policies", "app/policies"
      end

      private

      def indent_each_line(str, tabs:)
        indetation = "\t" * tabs
        lines = str.split("\n")
        lines.map { |line| "#{indetation}#{line}" }.join("\n") + "\n"
      end
    end
  end
end

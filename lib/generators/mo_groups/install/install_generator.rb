require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class InstallGenerator < Rails::Generators::Base
      def generate_install
        run "rails g mo_groups:migrations"
        run "rails g mo_groups:models"
        run "rails g mo_groups:controllers"
        run "rails g mo_groups:views"
        run "rails g mo_groups:tests"
      end
    end
  end
end

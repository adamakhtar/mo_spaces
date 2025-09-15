require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def generate_install
        # run the migrations generator
        run "rails g mo_groups:migrations"

        # run the models generator
        run "rails g mo_groups:models"
      end
    end
  end
end

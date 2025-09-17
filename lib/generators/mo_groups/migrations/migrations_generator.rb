require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class MigrationsGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../db", __dir__)

      def generate_migrations
        directory "migrate", "db/migrate"
      end
    end
  end
end

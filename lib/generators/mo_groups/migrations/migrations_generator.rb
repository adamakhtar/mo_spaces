require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class MigrationsGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration
      source_root File.expand_path("templates", __dir__)

      def generate_migrations
        migration_template(
          "create_users.rb",
          "db/migrate/create_users.rb"
        )

        migration_template(
          "create_spaces.rb",
          "db/migrate/create_spaces.rb"
        )

        migration_template(
          "create_space_users.rb",
          "db/migrate/create_space_users.rb"
        )

        migration_template(
          "create_space_invitations.rb",
          "db/migrate/create_space_invitations.rb"
        )
      end
    end
  end
end

require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ModelGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      class_option :group, type: :string, default: "Group",
                   desc: "Name of the group model (default: Group)"
      class_option :user, type: :string, default: "User",
                   desc: "Name of the user model (default: User)"
      class_option :group_user, type: :string, default: "GroupUser",
                   desc: "Name of the join model (default: GroupUser)"

      def generate_migrations
        generate_user_migration
        generate_group_migration
        generate_group_user_migration
        generate_invitation_migration
      end

      def generate_models
        generate_user_model
        generate_group_model
        generate_group_user_model
        generate_invitation_model
      end

      private

      def generate_user_model
        if File.exist?(File.join(destination_root, user_model_path))
          inject_into_existing_user_model
        else
          template "models/user.rb.erb", user_model_path
        end
      end

      def generate_group_model
        if File.exist?(File.join(destination_root, group_model_path))
          inject_into_existing_group_model
        else
          template "models/group.rb.erb", group_model_path
        end
      end

      def generate_group_user_model
        template "models/group_user.rb.erb", group_user_model_path
      end

      def generate_invitation_model
        template "models/invitation.rb.erb", invitation_model_path
      end

      def generate_user_migration
        return if user_model_exists?

        migration_template "migrations/create_users.rb.erb",
                           "db/migrate/create_#{user_table_name}.rb"
      end

      def generate_group_migration
        return if group_model_exists?

        migration_template "migrations/create_groups.rb.erb",
                           "db/migrate/create_#{group_table_name}.rb"
      end

      def generate_group_user_migration
        migration_template "migrations/create_group_users.rb.erb",
                           "db/migrate/create_#{group_user_table_name}.rb"
      end

      def generate_invitation_migration
        migration_template "migrations/create_invitations.rb.erb",
                           "db/migrate/create_#{invitation_table_name}.rb"
      end

      def inject_into_existing_user_model
        # No injection for now - just empty models
      end

      def inject_into_existing_group_model
        # No injection for now - just empty models
      end

      # Model names and paths
      def user_class_name
        options[:user]
      end

      def group_class_name
        options[:group]
      end

      def group_user_class_name
        options[:group_user]
      end

      def invitation_class_name
        "#{group_class_name}Invitation"
      end

      def user_model_path
        File.join("app/models", "#{user_class_name.underscore}.rb")
      end

      def group_model_path
        File.join("app/models", "#{group_class_name.underscore}.rb")
      end

      def group_user_model_path
        File.join("app/models", "#{group_user_class_name.underscore}.rb")
      end

      def invitation_model_path
        File.join("app/models", "#{invitation_class_name.underscore}.rb")
      end

      # Table names
      def user_table_name
        user_class_name.underscore.pluralize
      end

      def group_table_name
        group_class_name.underscore.pluralize
      end

      def group_user_table_name
        group_user_class_name.underscore.pluralize
      end

      def invitation_table_name
        invitation_class_name.underscore.pluralize
      end

      # Foreign key names
      def user_foreign_key
        "#{user_class_name.underscore}_id"
      end

      def group_foreign_key
        "#{group_class_name.underscore}_id"
      end

      # Model existence checks (before generation)
      def user_model_exists?
        File.exist?(File.join(destination_root, user_model_path))
      end

      def group_model_exists?
        File.exist?(File.join(destination_root, group_model_path))
      end
    end
  end
end

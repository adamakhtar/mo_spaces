require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ModelsGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../app", __dir__)

      def generate_models
        directory "models", "app/models"
      end

      def update_exsting_user_model
        inject_into_class "app/models/user.rb", "User" do
          code = <<~RUBY
          has_many :space_users, dependent: :destroy
          has_many :spaces, through: :space_users
          RUBY

          # prefix indentation that heredoc ignores
          code.split("\n").map { |line| "\t#{line}" }.join("\n")
        end
      end
    end
  end
end

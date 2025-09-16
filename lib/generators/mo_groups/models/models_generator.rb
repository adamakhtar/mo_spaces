require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ModelsGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def generate_models
        models_path = Pathname.new(destination_root).join("app/models")
        template "current.rb", models_path.join("current.rb")
        template "user.rb", models_path.join("user.rb")
        template "space.rb", models_path.join("space.rb")
        template "space_user.rb", models_path.join("space_user.rb")
        template "space_invitation.rb", models_path.join("space_invitation.rb")
      end
    end
  end
end

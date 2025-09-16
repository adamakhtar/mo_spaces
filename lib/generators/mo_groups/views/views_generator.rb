require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ViewsGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def generate_views
        views_path = Pathname.new(destination_root).join("app/views")
        directory "spaces/", views_path.join("spaces/")
      end
    end
  end
end

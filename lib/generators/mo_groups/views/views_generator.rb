require "rails/generators"
require "rails/generators/active_record"

module MoGroups
  module Generators
    class ViewsGenerator < Rails::Generators::Base
      source_root File.expand_path("../../../../app/views", __dir__)

      def generate_views
        directory "spaces/", "app/views/spaces/"
      end
    end
  end
end

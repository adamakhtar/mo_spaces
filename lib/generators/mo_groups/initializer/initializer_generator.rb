module MoGroups
  module Generators
    class InitializerGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def copy_initializer_file
        copy_file "mo_groups.rb", "config/initializers/mo_groups.rb"
      end
    end
  end
end

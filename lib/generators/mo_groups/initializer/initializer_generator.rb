module MoGroups
  module Generators
    class InitializerGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def copy_initializer_files
        copy_file "mo_groups.rb", "config/initializers/mo_groups.rb"
        copy_file "session_store.rb", "config/initializers/session_store.rb"
      end
    end
  end
end

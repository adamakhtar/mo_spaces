# Configure Rails Environment
ENV["RAILS_ENV"] = "test"
require "debug"

class ActiveSupport::TestCase
  parallelize(workers: 1)
end

module TestPaths
  def self.project_root_path
    Pathname.new(File.expand_path("..", __dir__))
  end

  def self.tmp_path
    project_root_path.join("tmp")
  end
end

require_relative "helpers/suite_cleaner"
SuiteCleaner.prepare(TestPaths.project_root_path) # must come before loading the dummmy app

require_relative "../test/dummy/config/environment"
ActiveRecord::Migrator.migrations_paths = [ File.expand_path("../test/dummy/db/migrate", __dir__) ]
require "rails/test_help"
require_relative "helpers/authentication_helpers"

# Disable parallel testing for now. There seems to be a cross process interfernce with generating
# and cleaning up files.

ActionDispatch::IntegrationTest.include AuthenticationHelpers::IntegrationTests
# Cleanup after all tests complete
Minitest.after_run do
  SuiteCleaner.cleanup(TestPaths.project_root_path)
end

# Load fixtures from the engine
if ActiveSupport::TestCase.respond_to?(:fixture_paths=)
  ActiveSupport::TestCase.fixture_paths = [ File.expand_path("fixtures", __dir__) ]
  ActionDispatch::IntegrationTest.fixture_paths = ActiveSupport::TestCase.fixture_paths
  ActiveSupport::TestCase.file_fixture_path = File.expand_path("fixtures", __dir__) + "/files"
  ActiveSupport::TestCase.fixtures :all
end

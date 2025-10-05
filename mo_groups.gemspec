require_relative "lib/mo_groups/version"

Gem::Specification.new do |spec|
  spec.name        = "mo_groups"
  spec.version     = MoGroups::VERSION
  spec.authors     = [ "Adam Akhtar" ]
  spec.email       = [ "adamsubscribe@googlemail.com" ]
  spec.homepage    = "https://github.com/adamakhtar/mo_groups"
  spec.summary     = "Rails engine for managing users in multiple group types"
  spec.description = "A mountable Rails engine that provides functionality for managing users in multiple group types (e.g., Company, Team) with roles, invitations, and configurable data handling."
  spec.license     = "MIT"

  # Prevent pushing this gem to RubyGems.org. To allow pushes either set the "allowed_push_host"
  # to allow pushing to a single host or delete this section to allow pushing to any host.
  spec.metadata["allowed_push_host"] = "https://rubygems.org"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/adamakhtar/mo_groups"
  spec.metadata["changelog_uri"] = "https://github.com/adamakhtar/mo_groups/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", ">= 8.0.2.1"
  spec.add_development_dependency "debug"
  spec.add_development_dependency "minitest-reporters"
  spec.add_development_dependency "mocha"
end

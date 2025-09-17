module SuiteCleaner
  # Prepare the suite for testing by running the gem's generator to generate the models into the
  # dummy app. This must occur before the dummy app is loaded otherwise they models will not get
  # loaded by the dummy app

  def self.prepare(project_root_path)
    clean_dummy_project(project_root_path)
    run_generator(project_root_path)
  end

  # Cleanup the suite by deleting the model files.
  def self.cleanup(project_root_path)
    clean_dummy_project(project_root_path)
  end

  def self.clean_dummy_project(project_root_path)
    delete_files_in_directory(
      root_path: project_root_path,
      directory: "test/dummy/app/controllers",
      ignore_files: %w[
        test/dummy/app/controllers/application_controller.rb
        test/dummy/app/controllers/sessions_controller.rb
      ]
    )

    delete_files_in_directory(
      root_path: project_root_path,
      directory: "test/dummy/app/views",
      ignore_files: %w[
        test/dummy/app/views/layouts/*
        test/dummy/app/views/pwa/*
      ]
    )

    delete_files_in_directory(
      root_path: project_root_path,
      directory: "test/dummy/app/models",
      ignore_files: %w[
        test/dummy/app/models/application_record.rb
      ]
    )

    delete_files_in_directory(
      root_path: project_root_path,
      directory: "test/dummy/test/",
      ignore_files: []
    )

    # git restore existing files that were amended by the generator
    `git restore test/dummy/config/routes.rb`
  end

  def self.delete_files_in_directory(root_path:, directory:, ignore_files:)
    absolute_directory_glob = Pathname.new(root_path).join(directory, "**", "*")
    absolute_ignore_file_paths = ignore_files.map { Pathname.new(root_path).join(_1) }

    Dir.glob(absolute_directory_glob).each do |absolute_file_path|
      next if File.directory?(absolute_file_path)
      next if absolute_ignore_file_paths.any? { File.fnmatch(_1.to_s, absolute_file_path.to_s) }

      File.delete(absolute_file_path)
    end
  end

  def self.run_generator(project_root_path)
    # This logic occurs before the rails environment is loaded (see above) so need to require
    # a minimal environment in order to be able to run the gem's generator.
    require "rails/generators"
    require File.expand_path("lib/generators/mo_groups/models/models_generator", project_root_path)
    require File.expand_path("lib/generators/mo_groups/controllers/controllers_generator", project_root_path)
    require File.expand_path("lib/generators/mo_groups/views/views_generator", project_root_path)
    require File.expand_path("lib/generators/mo_groups/tests/tests_generator", project_root_path)

    dummy_root_path = File.expand_path("test/dummy", project_root_path)
    Rails::Generators.invoke("mo_groups:models", [], destination_root: dummy_root_path)
    Rails::Generators.invoke("mo_groups:controllers", [], destination_root: dummy_root_path)
    Rails::Generators.invoke("mo_groups:views", [], destination_root: dummy_root_path)
    Rails::Generators.invoke("mo_groups:tests", [], destination_root: dummy_root_path)
  end
end
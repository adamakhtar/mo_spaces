module SuiteCleaner
  # Prepare the suite for testing by running the gem's generator to generate the models into the
  # dummy app. This must occur before the dummy app is loaded otherwise they models will not get
  # loaded by the dummy app.
  def self.prepare(project_root_path)
    delete_generated_files(project_root_path)
    run_generator(project_root_path)
  end

  # Cleanup the suite by deleting the model files.
  def self.cleanup(project_root_path)
    delete_generated_files(project_root_path)
  end

  def self.delete_generated_files(project_root_path)
    # Get all changed files in test/dummy (relative to test/dummy)
    all_changed_files = `git status --porcelain`.lines.map(&:strip)
    # Important! Filter for changed files in test/dummy. Don't delete uncommited code in root project
    changed_file_entries_in_dummy = all_changed_files.filter_map do |line|
      # line contains git status and filepath -> "M test/dummy/config/routes.rb"
      filepath = line.split(" ")[1]
      next unless filepath&.start_with?("test/dummy/")
      line # Keep the whole line with status code
    end

    # git reset all files in changed_file_entries_in_dummy
    changed_file_entries_in_dummy.each do |line|
      status_code, file = line.split(" ") # "AM lib/some_file.rb"
      next if File.directory?(File.join(project_root_path, file))

      if status_code == "??" # Untracked file
        File.delete(File.join(project_root_path, file))
      else # Modified, added, or deleted tracked file
        system("git restore #{file}")
      end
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
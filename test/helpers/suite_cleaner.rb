module SuiteCleaner
  # Prepare the suite for testing by running the gem's generator to generate the models into the
  # dummy app. This must occur before the dummy app is loaded otherwise they models will not get
  # loaded by the dummy app.
  def self.prepare(project_root_path)
    delete_model_files(project_root_path)
    generate_models(project_root_path)
  end

  # Cleanup the suite by deleting the model files.
  def self.cleanup(project_root_path)
    delete_model_files(project_root_path)
  end

  def self.delete_model_files(project_root_path)
    puts "Deleting model files, #{project_root_path}"
    models_dir = File.expand_path("test/dummy/app/models", project_root_path)

    models = [
      "space.rb",
      "space_user.rb",
      "space_invitation.rb",
      "user.rb"
    ]

    Dir.entries(models_dir).each do |file|
      if models.include?(file)
        File.delete(File.join(models_dir, file))
      end
    end
  end

  def self.generate_models(project_root_path)
    # This logic occurs before the rails environment is loaded (see above) so need to require
    # a minimal environment in order to be able to run the gem's generator.
    require "rails/generators"
    require File.expand_path("lib/generators/mo_groups/models/models_generator", project_root_path)

    destination_root = File.expand_path("test/dummy", project_root_path)
    Rails::Generators.invoke("mo_groups:models", [], destination_root: destination_root)
  end
end
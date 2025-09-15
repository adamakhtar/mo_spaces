module TestPaths
  def self.project_root_path
    Pathname.new(File.expand_path("..", __dir__))
  end

  def self.tmp_path
    project_root_path.join("tmp")
  end
end
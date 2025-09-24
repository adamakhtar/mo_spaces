require "mo_groups/version"
require "mo_groups/engine"
require "mo_groups/configuration"

module MoGroups
  class << self
    attr_accessor :config
  end

  def self.configure(&block)
    block.call(config)
    config.validate!
    config.freeze
  end

  # acccess configuration object
  def self.config
    @config ||= Configuration.new
  end
end

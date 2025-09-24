module MoGroups::ConfigTestHelpers
  def with_stubbed_config(settings={}, &block)
    original_config = MoGroups.config
    stubbed_config = MoGroups::Configuration.new(**settings)
    MoGroups.config = stubbed_config
    block.call
  ensure
    MoGroups.config = original_config
  end
end
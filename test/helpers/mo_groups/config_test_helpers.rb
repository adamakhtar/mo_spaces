module MoGroups::ConfigTestHelpers
  def with_stubbed_config(settings = {}, &block)
    original_config = MoGroups.config

    settings = valid_config_settings(settings)
    stubbed_config = MoGroups::Configuration.new(**settings)
    MoGroups.config = stubbed_config
    block.call
  ensure
    MoGroups.config = original_config
  end

  def valid_config_settings(overrides = {})
    {
      access_space_path: "/dashboard",
      space_ownership_limit_per_user: 1,
      subdomain_regex: /\A[a-z0-9]+\z/
    }.merge(overrides)
  end
end

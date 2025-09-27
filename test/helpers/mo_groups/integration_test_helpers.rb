module MoGroups::IntegrationTestHelpers
  def within_subdomain(subdomain_or_space, &block)
    subdomain = subdomain_or_space.is_a?(Space) ? subdomain_or_space.subdomain : subdomain_or_space
    host! "#{subdomain}.example.com"
    block.call
    host! "www.example.com"
  end
end
MoGroups.configure do |config|
  config.space_ownership_limit_per_user = 1
  config.subdomain_regex = /\A[a-z0-9]+\z/
end

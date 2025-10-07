MoGroups.configure do |config|
  # value of nil means no upper limit
  config.space_ownership_limit_per_user = 1

  # regex for a valid subdomain. Used in space model validation and routes constraints.
  config.subdomain_regex = /\A[a-z0-9]+\z/
end

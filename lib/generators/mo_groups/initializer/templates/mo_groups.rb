MoGroups.configure do |config|
  # path to direct user to to access their space e.g. a dashboard etc
  config.access_space_path = "/dashboard"

  # value of nil means no upper limit
  config.space_ownership_limit_per_user = 1

  # regex for a valid subdomain. Used in space model validation and routes constraints.
  config.subdomain_regex = /\A[a-z0-9]+\z/
end

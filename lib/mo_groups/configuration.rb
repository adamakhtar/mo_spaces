module MoGroups
  class Configuration
    # value of nil means no upper limit
    attr_accessor :space_ownership_limit_per_user

    # regex to used in Space validation and in routes.rb to constraint the subdomain routes.
    attr_accessor :subdomain_regex

    def initialize(space_ownership_limit_per_user: nil, subdomain_regex: nil)
      @space_ownership_limit_per_user = space_ownership_limit_per_user
      @subdomain_regex = subdomain_regex
    end

    def user_can_own_multiple_spaces?
      space_ownership_limit_per_user.nil? || space_ownership_limit_per_user > 1
    end

    def validate!
      raise ArgumentError, "invalid config. Expected an integer for space_ownership_limit_per_user: #{space_ownership_limit_per_user}" unless space_ownership_limit_per_user.is_a?(Integer)
      raise ArgumentError, "invalid config. Expected a regex for subdomain_regex: #{subdomain_regex}" unless subdomain_regex.is_a?(Regexp)
    end
  end
end

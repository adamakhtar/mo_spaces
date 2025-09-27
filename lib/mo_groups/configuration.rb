module MoGroups
  class Configuration
    # path to direct user to to access their space e.g. a dashboard etc
    attr_accessor :access_space_path

    # value of nil means no upper limit
    attr_accessor :space_ownership_limit_per_user

    # regex to used in Space validation and in routes.rb to constraint the subdomain routes.
    attr_accessor :subdomain_regex

    def initialize(access_space_path: nil, space_ownership_limit_per_user: nil, subdomain_regex: nil)
      @access_space_path = access_space_path
      @space_ownership_limit_per_user = space_ownership_limit_per_user
      @subdomain_regex = subdomain_regex
    end

    def user_can_own_multiple_spaces?
      space_ownership_limit_per_user.nil? || space_ownership_limit_per_user > 1
    end

    def validate!
      raise ArgumentError, "invalid config. Expected a string path for access_space_path: #{access_space_path}" unless access_space_path.is_a?(String)
      raise ArgumentError, "invalid config. Expected an integer for space_ownership_limit_per_user: #{space_ownership_limit_per_user}" unless space_ownership_limit_per_user.is_a?(Integer)
      raise ArgumentError, "invalid config. Expected a regex for subdomain_regex: #{subdomain_regex}" unless subdomain_regex.is_a?(Regexp)
    end
  end
end

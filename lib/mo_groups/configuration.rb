module MoGroups
  class Configuration
    attr_accessor :redirect_unauthenticated_user_to_path

    def initialize
      @redirect_unauthenticated_user_to_path = "/"
    end
  end
end

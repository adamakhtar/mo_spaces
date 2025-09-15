module MoGroups
  class Group < Module

    def initialize(user_config: {}, group_user_config: {})
      super()
      @user_config = user_config.reverse_merge({association_name: "users", class_name: "User"})
      @group_user_config = group_user_config.reverse_merge({association_name: "group_users", class_name: "GroupUser"})
      freeze
    end

    def included(base)
      base.extend ClassMethods.new(user_config, group_user_config)
    end

    private

    attr_reader :user_config, :group_user_config

    class ClassMethods < Module
      def initialize(user_config, group_user_config)
        super()

        define_method(:create_with_admin) do |user|
          debugger
          transaction do
            group = create!
            group_user = send(group_user_config[:association_name]).create!(user: user, role: "admin")
            group
          end
        end

        freeze
      end
    end
  end
end

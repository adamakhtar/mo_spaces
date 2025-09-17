# This file is to help with authentication in tests.
# In a real host application, Devise and its session helpers would be used.
module AuthenticationHelpers
  module IntegrationTests
    def sign_in(user)
      post sessions_path, params: { id: user.id }
      assert_response :ok
    end

    def sign_out
      delete session_path(user.id)
    end
  end
end

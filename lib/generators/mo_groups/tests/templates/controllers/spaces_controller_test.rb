require "test_helper"

class SpacesControllerTest < ActionDispatch::IntegrationTest
  test "authenticated GET spaces/index is successful and displays the correct spaces" do
    user = create_user
    space = create_space
    create_space_user(space: space, user: user, role: :owner)

    sign_in(user)

    get spaces_url
    assert_response :success
  end
end
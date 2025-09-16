require "test_helper"

class SpacesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    create_space
    get spaces_url
    assert_response :success
  end
end
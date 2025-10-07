require "test_helper"

# Test tenant areas enforce non tenant members are denied access

class Tenant::AuthorisationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  include MoGroups::IntegrationTestHelpers
  include MoGroups::Factories

  def self.all_tenant_routes
    Rails.application.routes.routes.map do |route|
      path = route.path.spec.to_s # e.g. "tenant/spaces/:space_id/space_users/:id/edit(.:format)"
      next if !path.starts_with?("/tenant")

      trailing_format_regex = /\(.*\)$/ # e.g. "(.:format)"
      segment_regex = /:(\w+)/ # e.g. ":space_id", ":id" etc

      # remove the trailing format regex
      path_with_segments = path.sub(trailing_format_regex, "")
      # create a stubbed path with all segments :user_id, :id etc replaced with "1"
      stubbed_path = path_with_segments.gsub(segment_regex, "1")

      { verb: route.verb, path_with_segments:, stubbed_path: }
    end.compact
  end

  all_tenant_routes.each do |route|
    test "[AUTHORISATION] : #{route[:verb]} #{route[:path_with_segments]} denies access when user is not member of the space" do
      space = create_space
      user = create_user

      sign_in user

      within_subdomain(space) do
        self.send(route[:verb].downcase, route[:stubbed_path])
      end

      assert_redirected_to root_path
      assert_match "You are not authorized to access this page.", flash[:alert]
    end
  end
end

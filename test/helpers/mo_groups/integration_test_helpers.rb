module MoGroups::IntegrationTestHelpers
  def within_subdomain(subdomain_or_space, &block)
    subdomain = subdomain_or_space.is_a?(Space) ? subdomain_or_space.subdomain : subdomain_or_space
    host! "#{subdomain}.example.com"
    block.call
    host! "www.example.com"
  end

  # mock_policy(UserPolicy, actor: current_user, record: @user, queries: { update?: true, show?: true })
  def mock_policy(policy_class, actor:, record:, queries:)
    policy_mock = mock("policy_mock")
    queries.each_pair do |query, return_value|
      policy_mock.expects(query).returns(return_value)
    end

    policy_class.expects(:new).with(actor, record).returns(policy_mock)
  end
end

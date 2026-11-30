# ported from community_bookshelf test/lib/rack_attack_test.rb, minus its API token and cookie
# bucketing tests: there's no API here yet (#70).
require "test_helper"

class RackAttackTest < ActiveSupport::TestCase
  test "a non-hash scope param yields no email instead of raising" do
    ["session=foo", "session[]=a", "session[email][]=a"].each do |body|
      env = Rack::MockRequest.env_for("/session", :method => "POST", :input => body, "CONTENT_TYPE" => "application/x-www-form-urlencoded")
      assert_nil Rack::Attack.submitted_email(Rack::Attack::Request.new(env), "session"), body
    end
  end

  test "a malformed JSON body yields no email" do
    env = Rack::MockRequest.env_for("/session", :method => "POST", :input => "{not json", "CONTENT_TYPE" => "application/json")
    assert_nil Rack::Attack.submitted_email(Rack::Attack::Request.new(env), "session")
  end

  test "route_path drops a format suffix and trailing slash" do
    ["/session", "/session.json", "/session.html", "/session/"].each do |path|
      assert_equal "/session", Rack::Attack.route_path(Rack::Attack::Request.new(Rack::MockRequest.env_for(path))), path
    end
  end
end

require "rails_helper"

RSpec.describe "Request parameter filtering" do
  it "redacts the key from a request path" do
    env = Rack::MockRequest.env_for("/secrets/example?key=sample&view=preview")
    env["action_dispatch.parameter_filter"] = Rails.application.config.filter_parameters

    expect(ActionDispatch::Request.new(env).filtered_path).to eq("/secrets/example?key=[FILTERED]&view=preview")
  end
end

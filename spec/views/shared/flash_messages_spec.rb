require "rails_helper"

RSpec.describe "shared/_flash_messages", type: :view do
  it "escapes plain text in a flash message" do
    flash[:message] = "Research & development"

    render partial: "shared/flash_messages"

    expect(rendered).to include("Research &amp; development")
  end
end

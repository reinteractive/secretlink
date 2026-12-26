require "rails_helper"

describe "Flash messages" do

  let(:from_email) { "from@example.com" }

  def sign_in
    auth_token = AuthToken.create!(email: from_email)
    visit auth_token_path(auth_token.hashed_token)
  end

  it "shows a verified email address as plain text" do
    to_email = "<i>to</i>@example.com"
    SecretService.encrypt_new_secret(from_email: from_email,
                                     to_email: to_email,
                                     secret: "Super Secret Message",
                                     expire_at: Time.current + 7.days)
    secret_link = ActionMailer::Base.deliveries.last.text_part.to_s[/http\S+/]
    visit URI(secret_link).request_uri

    visit root_path

    within "#flash-message" do
      expect(page).to have_content("You have already verified your email as #{to_email}.")
      expect(page).to have_no_css("i")
    end
  end

  it "links a verified sender to the new secret page" do
    sign_in
    visit root_path

    within("#flash-message") { click_link "create another secret" }

    expect(page).to have_current_path(new_secret_path)
  end

  it "shows each validation error on its own line" do
    sign_in
    click_button "Send your Secret"

    within "#flash-message" do
      expect(page).to have_content("Please enter a secret to share with the recipient")
      expect(page).to have_no_content("<br")
      expect(page).to have_css("br", count: 1)
    end
  end

end

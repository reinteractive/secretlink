require 'capybara/rails'
require 'capybara/rspec'
require "selenium/webdriver"

# Backport the Chrome 158+ storage reset fix until Capybara ships it.
# https://github.com/teamcapybara/capybara/pull/2868
module ChromeStorageReset
  def reset!
    return super unless @browser

    origin = Addressable::URI.parse(current_url)&.origin
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError => error
    raise unless error.message.include?("* is not a valid URL")

    execute_cdp("Network.clearBrowserCookies")
    if origin&.start_with?("http://", "https://") && clear_all_storage?
      execute_cdp("Storage.clearDataForOrigin", origin: origin, storageTypes: "local_storage")
    end
  end
end

if Capybara::VERSION == "3.40.0"
  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageReset)
end

Capybara.register_driver :chrome do |app|
  Capybara::Selenium::Driver.new(app, browser: :chrome)
end

Capybara.register_driver :headless_chrome do |app|
  options = ::Selenium::WebDriver::Chrome::Options.new.tap do |opts|
    opts.args << '--headless'
    opts.args << '--disable-site-isolation-trials'
    opts.args << '--no-sandbox'
  end

  options.add_preference(:download, prompt_for_download: false, default_directory: Rails.root.join('tmp/capybara/downloads'))
  options.add_preference(:browser, set_download_behavior: { behavior: 'allow' })

  Capybara::Selenium::Driver.new(app, browser: :chrome, timeout: 120, options:)
end

Capybara.javascript_driver = :headless_chrome
Capybara.default_max_wait_time = 15

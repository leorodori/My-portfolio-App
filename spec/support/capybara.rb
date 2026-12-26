require "capybara/rspec"
require "socket"

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  config.before(:each, type: :system, js: true) do
    selenium_url = ENV.fetch("SELENIUM_REMOTE_URL", "http://selenium:4444/wd/hub")
    app_host_ip = Socket.ip_address_list.find(&:ipv4_private?)&.ip_address

    driven_by :selenium, using: :headless_chrome, screen_size: [1400, 900], options: {
      browser: :remote,
      url: selenium_url
    } do |options|
      options.add_argument("--no-sandbox")
      options.add_argument("--disable-dev-shm-usage")
      options.add_argument("--disable-gpu")
    end

    Capybara.server_host = "0.0.0.0"
    Capybara.app_host = "http://#{app_host_ip}:#{Capybara.server_port}" if app_host_ip
  end
end

if defined?(Capybara::Selenium::Driver::ChromeDriver)
  module ChromeResetWithoutWildcard
    private

    def execute_cdp(cmd, params = {})
      if cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"
        super("Network.clearBrowserCookies")
        return
      end

      super
    end
  end

  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcard)
end

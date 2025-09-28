require 'rails_helper'

RSpec.describe "Body Margins Fix", type: :system do
  describe "Content margins and spacing" do
    before do
      # Start the Rails server if needed
      visit root_path
    end

    it "captures homepage layout with proper margins" do
      # Test desktop layout
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/body_margins_homepage_desktop.png")
      
      # Test tablet layout
      page.driver.browser.manage.window.resize_to(768, 1024)
      page.save_screenshot("tmp/screenshots/body_margins_homepage_tablet.png")
      
      # Test mobile layout
      page.driver.browser.manage.window.resize_to(375, 812)
      page.save_screenshot("tmp/screenshots/body_margins_homepage_mobile.png")
    end

    it "captures services page layout" do
      visit services_path
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/body_margins_services_desktop.png")
    end

    it "captures case studies page layout" do
      visit case_studies_path
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/body_margins_case_studies_desktop.png")
    end

    it "captures contact page layout" do
      visit contact_path
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/body_margins_contact_desktop.png")
    end

    it "verifies content has proper breathing room" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Visual checks to verify:
      # 1. Content is not touching browser edges
      # 2. Consistent margins across pages
      # 3. Full-width sections properly break out when intended
      # 4. Text remains readable with proper spacing
      
      expect(page).to have_content("Ship Production-Ready Code")
      
      # Take a final verification screenshot
      page.save_screenshot("tmp/screenshots/body_margins_verification.png")
    end
  end
end
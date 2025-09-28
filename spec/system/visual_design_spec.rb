# spec/system/visual_design_spec.rb
require 'rails_helper'

RSpec.describe "Homepage Visual Design", type: :system do
  before do
    driven_by(:selenium, using: :chrome, screen_size: [1440, 900])
  end

  describe "Homepage Spacing Issues Analysis" do
    before do
      visit root_path
    end

    it "captures desktop layout for spacing analysis - BEFORE fixes" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep 2
      
      # Take full page screenshot to analyze spacing issues
      page.save_screenshot("tmp/screenshots/homepage_desktop_before_spacing_fix.png")
      
      # Visual checks to perform:
      # - Check vertical spacing between sections inside <main>
      # - Identify sections that need margin separation
      # - Ensure call-to-action sections remain full-width
      # - Verify responsive behavior
    end

    it "captures tablet layout for spacing analysis - BEFORE fixes" do
      page.driver.browser.manage.window.resize_to(768, 1024)
      
      # Wait for responsive adjustments
      sleep 2
      
      page.save_screenshot("tmp/screenshots/homepage_tablet_before_spacing_fix.png")
    end

    it "captures mobile layout for spacing analysis - BEFORE fixes" do
      page.driver.browser.manage.window.resize_to(375, 812)
      
      # Wait for responsive adjustments
      sleep 2
      
      page.save_screenshot("tmp/screenshots/homepage_mobile_before_spacing_fix.png")
    end
  end

  describe "Homepage Spacing After Fix Verification" do
    before do
      visit root_path
    end

    it "captures desktop layout after spacing fixes - AFTER" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep 2
      
      # Take screenshots to verify fixes
      page.save_screenshot("tmp/screenshots/homepage_desktop_after_spacing_fix.png")
      
      # Visual verification:
      # - Sections should have proper vertical spacing between them
      # - Call-to-action sections should remain full-width
      # - Content should be properly separated with breathing room
    end

    it "captures tablet layout after spacing fixes - AFTER" do
      page.driver.browser.manage.window.resize_to(768, 1024)
      
      # Wait for responsive adjustments
      sleep 2
      
      page.save_screenshot("tmp/screenshots/homepage_tablet_after_spacing_fix.png")
    end

    it "captures mobile layout after spacing fixes - AFTER" do
      page.driver.browser.manage.window.resize_to(375, 812)
      
      # Wait for responsive adjustments
      sleep 2
      
      page.save_screenshot("tmp/screenshots/homepage_mobile_after_spacing_fix.png")
    end
  end
end
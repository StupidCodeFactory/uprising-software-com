require 'rails_helper'

RSpec.describe "Homepage Final Layout", type: :system do
  describe "Final Homepage Design Verification" do
    it "captures the final desktop layout with all fixes applied" do
      visit root_path
      
      # Wait for page to fully load and styles to apply
      expect(page).to have_content("Ship Production-Ready Code 3x Faster")
      expect(page).to have_content("AI-Enhanced Development Services")
      
      # Resize to desktop
      page.driver.browser.manage.window.resize_to(1440, 900)
      sleep 3 # Allow extra time for styles to apply
      
      # Take final screenshot
      page.save_screenshot("tmp/screenshots/homepage_desktop_final.png")
      
      puts "Final desktop screenshot saved!"
    end
    
    it "captures the final mobile layout with all fixes applied" do
      visit root_path
      
      # Wait for page to fully load
      expect(page).to have_content("Ship Production-Ready Code 3x Faster")
      
      # Resize to mobile
      page.driver.browser.manage.window.resize_to(375, 812)
      sleep 3 # Allow extra time for responsive styles to apply
      
      # Take final screenshot
      page.save_screenshot("tmp/screenshots/homepage_mobile_final.png")
      
      puts "Final mobile screenshot saved!"
    end
  end
end
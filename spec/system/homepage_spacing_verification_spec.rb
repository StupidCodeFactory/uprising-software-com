# spec/system/homepage_spacing_verification_spec.rb
require 'rails_helper'

RSpec.describe "Homepage Spacing Verification", type: :system do
  before do
    driven_by(:selenium, using: :chrome, screen_size: [1440, 900])
    visit root_path
    # Wait for page to fully load
    sleep 3
  end

  describe "Desktop Layout Verification" do
    it "captures hero and client logos sections" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Scroll to show hero and client logos transition
      page.execute_script("window.scrollTo(0, 400)")
      sleep 1
      
      page.save_screenshot("tmp/screenshots/desktop_hero_to_client_logos.png")
    end

    it "captures services section spacing" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Scroll to services section
      page.execute_script("window.scrollTo(0, 1000)")
      sleep 1
      
      page.save_screenshot("tmp/screenshots/desktop_services_section.png")
    end

    it "captures how we work section spacing" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Scroll to how we work section
      page.execute_script("window.scrollTo(0, 2000)")
      sleep 1
      
      page.save_screenshot("tmp/screenshots/desktop_how_we_work_section.png")
    end

    it "captures stats and case studies sections" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Scroll to stats (CTA) and case studies sections
      page.execute_script("window.scrollTo(0, 2800)")
      sleep 1
      
      page.save_screenshot("tmp/screenshots/desktop_stats_to_case_studies.png")
    end

    it "captures blog and final CTA sections" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Scroll to blog and final CTA sections
      page.execute_script("window.scrollTo(0, 4000)")
      sleep 1
      
      page.save_screenshot("tmp/screenshots/desktop_blog_to_final_cta.png")
    end
  end

  describe "Mobile Layout Verification" do
    it "captures mobile services section with spacing" do
      page.driver.browser.manage.window.resize_to(375, 812)
      
      # Scroll to services section on mobile
      page.execute_script("window.scrollTo(0, 1200)")
      sleep 2
      
      page.save_screenshot("tmp/screenshots/mobile_services_section.png")
    end

    it "captures mobile case studies section with spacing" do
      page.driver.browser.manage.window.resize_to(375, 812)
      
      # Scroll to case studies section on mobile
      page.execute_script("window.scrollTo(0, 3000)")
      sleep 2
      
      page.save_screenshot("tmp/screenshots/mobile_case_studies_section.png")
    end
  end
end
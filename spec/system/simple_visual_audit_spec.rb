require 'rails_helper'

RSpec.describe "Simple Visual Audit", type: :system do
  describe "Homepage Screenshots" do
    it "captures full homepage with scrolling" do
      visit "/"
      
      # Set desktop viewport
      page.driver.browser.manage.window.resize_to(1440, 900)
      sleep(1)
      
      # Capture full page
      puts "\n📸 Capturing full homepage screenshot..."
      save_and_open_page
      page.save_screenshot("tmp/screenshots/homepage_full.png")
      puts "✅ Saved: tmp/screenshots/homepage_full.png"
      
      # Capture hero section
      page.execute_script("window.scrollTo(0, 0)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/hero_section.png")
      puts "✅ Saved: tmp/screenshots/hero_section.png"
      
      # Capture services section  
      page.execute_script("window.scrollTo(0, 800)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/services_section.png")
      puts "✅ Saved: tmp/screenshots/services_section.png"
      
      # Capture how we work section
      page.execute_script("window.scrollTo(0, 1600)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/how_we_work_section.png")
      puts "✅ Saved: tmp/screenshots/how_we_work_section.png"
      
      # Capture case studies section
      page.execute_script("window.scrollTo(0, 2400)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/case_studies_section.png")
      puts "✅ Saved: tmp/screenshots/case_studies_section.png"
      
      # Capture blog section
      page.execute_script("window.scrollTo(0, 3200)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/blog_section.png")
      puts "✅ Saved: tmp/screenshots/blog_section.png"
      
      # Capture stats CTA section
      page.execute_script("window.scrollTo(0, 4000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/stats_section.png")
      puts "✅ Saved: tmp/screenshots/stats_section.png"
      
      # Capture final CTA and footer
      page.execute_script("window.scrollTo(0, document.body.scrollHeight)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/footer_section.png")
      puts "✅ Saved: tmp/screenshots/footer_section.png"
      
      puts "\n🎯 All screenshots captured successfully!"
      puts "Check tmp/screenshots/ for all captured images."
    end
    
    it "captures mobile homepage" do
      visit "/"
      
      # Set mobile viewport
      page.driver.browser.manage.window.resize_to(375, 812)
      sleep(1)
      
      # Capture full mobile page
      page.save_screenshot("tmp/screenshots/homepage_mobile_full.png")
      puts "✅ Saved mobile: tmp/screenshots/homepage_mobile_full.png"
      
      # Capture key mobile sections
      page.execute_script("window.scrollTo(0, 0)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/mobile_hero.png")
      
      page.execute_script("window.scrollTo(0, 1000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/mobile_services.png")
      
      page.execute_script("window.scrollTo(0, 2000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/mobile_middle.png")
      
      page.execute_script("window.scrollTo(0, document.body.scrollHeight)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/mobile_footer.png")
      
      puts "🎯 Mobile screenshots captured!"
    end
  end
end
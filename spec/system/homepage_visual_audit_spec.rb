require 'rails_helper'

RSpec.describe "Homepage Visual Audit", type: :system do
  before do
    # Create some sample blog posts for the blog preview section
    BlogPost.create!(
      title: "AI-Accelerated Development: The Future of Software Engineering",
      slug: "ai-accelerated-development",
      content: "Sample content for testing...",
      category: 'ai-in-software-development',
      status: 'published',
      published_at: 1.week.ago,
      created_at: 1.week.ago
    )
    
    BlogPost.create!(
      title: "Scaling Rails Applications to Handle Millions of Users",
      slug: "scaling-rails-applications",
      content: "Sample content for testing...",
      category: 'technical-deep-dives',
      status: 'published',
      published_at: 2.weeks.ago,
      created_at: 2.weeks.ago
    )
  end

  describe "Full Page Visual Audit" do
    before do
      visit root_path
    end

    it "captures complete homepage in sections - desktop view" do
      # Set desktop viewport
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep(1)
      
      # Capture hero section (top of page)
      page.execute_script("window.scrollTo(0, 0)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/01_hero_section_desktop.png")
      
      # Scroll and capture services section
      page.execute_script("window.scrollTo(0, 800)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/02_services_section_desktop.png")
      
      # Scroll and capture how we work section
      page.execute_script("window.scrollTo(0, 1600)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/03_how_we_work_section_desktop.png")
      
      # Scroll and capture case studies section
      page.execute_script("window.scrollTo(0, 2400)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/04_case_studies_section_desktop.png")
      
      # Scroll and capture blog preview section
      page.execute_script("window.scrollTo(0, 3200)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/05_blog_preview_section_desktop.png")
      
      # Scroll and capture stats/CTA section
      page.execute_script("window.scrollTo(0, 4000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/06_stats_cta_section_desktop.png")
      
      # Scroll to bottom to capture final CTA and footer
      page.execute_script("window.scrollTo(0, document.body.scrollHeight)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/07_final_cta_footer_desktop.png")
      
      # Capture full page screenshot for overview
      page.save_screenshot("tmp/screenshots/audit/00_full_page_desktop.png")
      
      puts "\n=== DESKTOP SCREENSHOTS CAPTURED ==="
      puts "Hero section: tmp/screenshots/audit/01_hero_section_desktop.png"
      puts "Services section: tmp/screenshots/audit/02_services_section_desktop.png"  
      puts "How we work section: tmp/screenshots/audit/03_how_we_work_section_desktop.png"
      puts "Case studies section: tmp/screenshots/audit/04_case_studies_section_desktop.png"
      puts "Blog preview section: tmp/screenshots/audit/05_blog_preview_section_desktop.png"
      puts "Stats/CTA section: tmp/screenshots/audit/06_stats_cta_section_desktop.png"
      puts "Final CTA/Footer: tmp/screenshots/audit/07_final_cta_footer_desktop.png"
      puts "Full page overview: tmp/screenshots/audit/00_full_page_desktop.png"
    end
    
    it "captures complete homepage in sections - mobile view" do
      # Set mobile viewport
      page.driver.browser.manage.window.resize_to(375, 812)
      
      # Wait for page to fully load
      sleep(1)
      
      # Capture hero section (top of page)
      page.execute_script("window.scrollTo(0, 0)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/01_hero_section_mobile.png")
      
      # Scroll and capture services section
      page.execute_script("window.scrollTo(0, 1000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/02_services_section_mobile.png")
      
      # Scroll and capture how we work section
      page.execute_script("window.scrollTo(0, 2000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/03_how_we_work_section_mobile.png")
      
      # Scroll and capture case studies section
      page.execute_script("window.scrollTo(0, 3000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/04_case_studies_section_mobile.png")
      
      # Scroll and capture blog preview section
      page.execute_script("window.scrollTo(0, 4000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/05_blog_preview_section_mobile.png")
      
      # Scroll and capture stats/CTA section
      page.execute_script("window.scrollTo(0, 5000)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/06_stats_cta_section_mobile.png")
      
      # Scroll to bottom to capture final CTA and footer
      page.execute_script("window.scrollTo(0, document.body.scrollHeight)")
      sleep(0.5)
      page.save_screenshot("tmp/screenshots/audit/07_final_cta_footer_mobile.png")
      
      # Capture full page screenshot for overview
      page.save_screenshot("tmp/screenshots/audit/00_full_page_mobile.png")
      
      puts "\n=== MOBILE SCREENSHOTS CAPTURED ==="
      puts "Hero section: tmp/screenshots/audit/01_hero_section_mobile.png"
      puts "Services section: tmp/screenshots/audit/02_services_section_mobile.png"
      puts "How we work section: tmp/screenshots/audit/03_how_we_work_section_mobile.png"
      puts "Case studies section: tmp/screenshots/audit/04_case_studies_section_mobile.png"
      puts "Blog preview section: tmp/screenshots/audit/05_blog_preview_section_mobile.png"
      puts "Stats/CTA section: tmp/screenshots/audit/06_stats_cta_section_mobile.png"
      puts "Final CTA/Footer: tmp/screenshots/audit/07_final_cta_footer_mobile.png"
      puts "Full page overview: tmp/screenshots/audit/00_full_page_mobile.png"
    end
  end
end
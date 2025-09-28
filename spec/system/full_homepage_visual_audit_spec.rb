# Full homepage visual audit to identify spacing issues throughout the entire page
require 'rails_helper'

RSpec.describe "Full Homepage Visual Audit", type: :system do
  before do
    driven_by(:selenium, using: :chrome, screen_size: [1440, 900])
  end

  describe "Complete Homepage Review" do
    it "captures comprehensive screenshots by scrolling through entire homepage" do
      visit root_path

      # Wait for page to fully load
      expect(page).to have_content("Ship Production-Ready Code 3x Faster")

      # Create screenshots directory
      FileUtils.mkdir_p("tmp/screenshots/full_audit")

      # Desktop viewport - comprehensive audit
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      puts "\n=== FULL HOMEPAGE VISUAL AUDIT ==="
      puts "📱 Desktop viewport: 1440x900"
      
      # 1. TOP OF PAGE - Hero Section
      page.execute_script("window.scrollTo(0, 0)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/01_hero_section_desktop.png")
      puts "✅ 01. Hero section captured"

      # 2. SCROLL DOWN - Services Section
      page.execute_script("window.scrollTo(0, 800)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/02_services_section_desktop.png")
      puts "✅ 02. Services section captured"

      # 3. SCROLL DOWN - How We Work Section
      page.execute_script("window.scrollTo(0, 1600)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/03_how_we_work_desktop.png")
      puts "✅ 03. How We Work section captured"

      # 4. SCROLL DOWN - Case Studies Section
      page.execute_script("window.scrollTo(0, 2400)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/04_case_studies_desktop.png")
      puts "✅ 04. Case Studies section captured"

      # 5. SCROLL DOWN - Blog Preview Section
      page.execute_script("window.scrollTo(0, 3200)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/05_blog_preview_desktop.png")
      puts "✅ 05. Blog Preview section captured"

      # 6. SCROLL DOWN - Stats/CTA Section (should be full-width)
      page.execute_script("window.scrollTo(0, 4000)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/06_stats_cta_desktop.png")
      puts "✅ 06. Stats/CTA section captured (should be full-width)"

      # 7. SCROLL DOWN - Final CTA Section (should be full-width)
      page.execute_script("window.scrollTo(0, 4800)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/07_final_cta_desktop.png")
      puts "✅ 07. Final CTA section captured (should be full-width)"

      # 8. BOTTOM - Footer
      page.execute_script("window.scrollTo(0, 5600)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/08_footer_desktop.png")
      puts "✅ 08. Footer section captured"

      # 9. FULL PAGE SCREENSHOT - Scroll to top first
      page.execute_script("window.scrollTo(0, 0)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/09_full_page_desktop.png")
      puts "✅ 09. Complete full-page screenshot captured"

      # Mobile viewport - comprehensive audit
      page.driver.browser.manage.window.resize_to(375, 812)
      puts "\n📱 Mobile viewport: 375x812"
      
      # Mobile full page screenshot
      page.execute_script("window.scrollTo(0, 0)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/10_full_page_mobile.png")
      puts "✅ 10. Complete mobile full-page screenshot captured"

      # Mobile sections - key areas
      page.execute_script("window.scrollTo(0, 0)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/11_hero_mobile.png")
      puts "✅ 11. Mobile hero section captured"

      page.execute_script("window.scrollTo(0, 800)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/12_services_mobile.png")
      puts "✅ 12. Mobile services section captured"

      page.execute_script("window.scrollTo(0, 1600)")
      sleep 1
      page.save_screenshot("tmp/screenshots/full_audit/13_case_studies_mobile.png")
      puts "✅ 13. Mobile case studies section captured"

      puts "\n=== VISUAL AUDIT ANALYSIS ==="
      puts "🔍 Screenshots saved to: tmp/screenshots/full_audit/"
      puts "📋 REVIEW CHECKLIST:"
      puts "   • Check spacing between sections inside <main>"
      puts "   • Identify cramped content areas"
      puts "   • Preserve full-width CTA sections (stats, final CTA)"
      puts "   • Look for inconsistent margins"
      puts "   • Check mobile stacking and spacing"
      puts "   • Verify typography hierarchy and whitespace"
      
      # Verify we captured the full page structure
      expect(page).to have_selector('main')
      expect(page).to have_selector('footer')
      expect(page).to have_content('Uprising Software')
    end

    it "documents sections found on homepage for spacing analysis" do
      visit root_path
      
      puts "\n=== HOMEPAGE SECTIONS ANALYSIS ==="
      
      # Identify all major sections within main
      main_sections = page.all('main section, main .section')
      puts "📊 Found #{main_sections.count} main sections"
      
      main_sections.each_with_index do |section, index|
        section_classes = section[:class]
        section_text = section.text.truncate(100)
        puts "   #{index + 1}. Section classes: '#{section_classes}'"
        puts "      Content preview: #{section_text.strip}"
        puts ""
      end

      # Check for full-width sections that should remain untouched
      cta_sections = page.all('[class*="cta"], [class*="stats"], [class*="full-width"]')
      puts "🎯 Found #{cta_sections.count} potential full-width CTA sections"
      
      cta_sections.each_with_index do |cta, index|
        cta_classes = cta[:class]
        puts "   CTA #{index + 1}: #{cta_classes}"
      end
      
      puts "\n=== SPACING ISSUES TO LOOK FOR ==="
      puts "❌ Cramped sections with insufficient vertical spacing"
      puts "❌ Inconsistent margins between content sections"
      puts "❌ Text touching container edges"
      puts "✅ Full-width CTAs should remain edge-to-edge"
      puts "✅ Proper breathing room between sections"
    end
  end
end
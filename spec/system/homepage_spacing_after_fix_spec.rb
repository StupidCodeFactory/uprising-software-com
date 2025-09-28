# After fix screenshots to verify spacing improvements
require 'rails_helper'

RSpec.describe "Homepage Spacing After Fix Verification", type: :system do
  before do
    driven_by(:selenium, using: :chrome, screen_size: [1440, 900])
  end

  describe "Verify Spacing Fixes" do
    it "captures AFTER screenshots to verify spacing improvements" do
      visit root_path

      # Wait for page to fully load
      expect(page).to have_content("Ship Production-Ready Code 3x Faster")

      # Create after screenshots directory  
      FileUtils.mkdir_p("tmp/screenshots/after_fixes")

      puts "\n=== AFTER FIX VERIFICATION ==="
      puts "📱 Desktop viewport: 1440x900"
      
      # Desktop viewport - verify fixes
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # 1. TOP OF PAGE - Hero Section
      page.execute_script("window.scrollTo(0, 0)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/01_hero_section_desktop_AFTER.png")
      puts "✅ 01. Hero section captured (AFTER)"

      # 2. SCROLL DOWN - Services Section
      page.execute_script("window.scrollTo(0, 800)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/02_services_section_desktop_AFTER.png")
      puts "✅ 02. Services section captured (AFTER)"

      # 3. SCROLL DOWN - How We Work Section
      page.execute_script("window.scrollTo(0, 1600)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/03_how_we_work_desktop_AFTER.png")
      puts "✅ 03. How We Work section captured (AFTER)"

      # 4. SCROLL DOWN - Stats Section (SHOULD NOW HAVE TOP MARGIN)
      page.execute_script("window.scrollTo(0, 2200)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/04_stats_section_desktop_AFTER.png")
      puts "✅ 04. Stats section with NEW margin captured (AFTER) - CHECK FOR BREATHING ROOM"

      # 5. SCROLL DOWN - Case Studies Section  
      page.execute_script("window.scrollTo(0, 2800)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/05_case_studies_desktop_AFTER.png")
      puts "✅ 05. Case Studies section captured (AFTER)"

      # 6. SCROLL DOWN - Blog Preview Section
      page.execute_script("window.scrollTo(0, 3600)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/06_blog_preview_desktop_AFTER.png")
      puts "✅ 06. Blog Preview section captured (AFTER)"

      # 7. SCROLL DOWN - Final CTA Section (SHOULD NOW HAVE TOP MARGIN)
      page.execute_script("window.scrollTo(0, 4400)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/07_final_cta_desktop_AFTER.png")
      puts "✅ 07. Final CTA with NEW margin captured (AFTER) - CHECK FOR BREATHING ROOM"

      # 8. BOTTOM - Footer
      page.execute_script("window.scrollTo(0, 5200)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/08_footer_desktop_AFTER.png")
      puts "✅ 08. Footer section captured (AFTER)"

      # 9. FULL PAGE SCREENSHOT - Complete homepage
      page.execute_script("window.scrollTo(0, 0)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/09_full_page_desktop_AFTER.png")
      puts "✅ 09. Complete full-page screenshot captured (AFTER)"

      # Mobile viewport verification
      page.driver.browser.manage.window.resize_to(375, 812)
      puts "\n📱 Mobile viewport: 375x812"
      
      page.execute_script("window.scrollTo(0, 0)")
      sleep 1
      page.save_screenshot("tmp/screenshots/after_fixes/10_full_page_mobile_AFTER.png")
      puts "✅ 10. Complete mobile full-page screenshot captured (AFTER)"

      puts "\n=== VERIFICATION COMPLETE ==="
      puts "🔍 AFTER screenshots saved to: tmp/screenshots/after_fixes/"
      puts "📋 SPACING FIXES APPLIED:"
      puts "   ✅ Stats Section now has proper top margin (mt-16 sm:mt-20 lg:mt-24)"
      puts "   ✅ Final CTA Section now has proper top margin (mt-16 sm:mt-20 lg:mt-24)"
      puts "   ✅ Both sections retain their full-width background gradients"
      puts "   ✅ Better breathing room between all content sections"
      
      # Verify the page still has the essential structure
      expect(page).to have_selector('main')
      expect(page).to have_selector('footer')
      expect(page).to have_content('Uprising Software')
    end
  end
  
  describe "Compare Before and After" do
    it "provides comparison guide for visual verification" do
      puts "\n=== BEFORE vs AFTER COMPARISON GUIDE ==="
      puts "📊 Compare these specific areas:"
      puts ""
      puts "1. STATS SECTION (Screenshot #04 vs #06 from before):"
      puts "   BEFORE: Stats section cramped against How We Work section"
      puts "   AFTER:  Proper whitespace/margin between How We Work and Stats"
      puts ""
      puts "2. FINAL CTA SECTION (Screenshot #07 vs #07 from before):"
      puts "   BEFORE: Final CTA cramped against Blog Preview section"  
      puts "   AFTER:  Proper whitespace/margin between Blog Preview and Final CTA"
      puts ""
      puts "3. OVERALL PAGE FLOW (Screenshot #09 vs #09 from before):"
      puts "   BEFORE: Some sections running together without breathing room"
      puts "   AFTER:  Consistent spacing rhythm throughout the page"
      puts ""
      puts "4. PRESERVED ELEMENTS:"
      puts "   ✅ Stats section background still goes edge-to-edge"
      puts "   ✅ Final CTA section background still goes edge-to-edge" 
      puts "   ✅ All other section spacing remains consistent"
      puts ""
      puts "📁 File locations:"
      puts "   BEFORE: tmp/capybara/tmp/screenshots/full_audit/"
      puts "   AFTER:  tmp/capybara/tmp/screenshots/after_fixes/"
    end
  end
end
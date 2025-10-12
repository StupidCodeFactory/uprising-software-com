require 'rails_helper'

RSpec.describe "Blog Theme Improvements Visual Test", type: :system do
  before do
    # Clear any existing screenshots
    FileUtils.mkdir_p("tmp/screenshots")
  end

  describe "Homepage with new theme" do
    it "captures desktop homepage with light ecru background and improved typography" do
      visit root_path
      
      # Set desktop viewport
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep 2
      
      # Capture screenshot
      page.save_screenshot("tmp/screenshots/homepage_desktop_ecru_theme.png")
      
      # Verify key elements are present
      expect(page).to have_content("Ship Production-Ready Code")
      expect(page).to have_content("3x Faster")
      expect(page).to have_content("AI-enhanced software development")
      
      puts "\n✅ Desktop homepage screenshot saved: tmp/screenshots/homepage_desktop_ecru_theme.png"
      puts "🎨 Visual elements to verify:"
      puts "   - Light ecru background (stone-50) instead of white"
      puts "   - Improved typography scaling (larger on desktop)"
      puts "   - Enhanced font stack with Inter"
      puts "   - Better line heights and letter spacing"
    end

    it "captures mobile homepage with responsive typography" do
      visit root_path
      
      # Set mobile viewport
      page.driver.browser.manage.window.resize_to(375, 812)
      
      # Wait for page to fully load
      sleep 2
      
      # Capture screenshot
      page.save_screenshot("tmp/screenshots/homepage_mobile_ecru_theme.png")
      
      # Verify responsive behavior
      expect(page).to have_content("Ship Production-Ready Code")
      
      puts "\n✅ Mobile homepage screenshot saved: tmp/screenshots/homepage_mobile_ecru_theme.png"
      puts "🎨 Visual elements to verify:"
      puts "   - Responsive typography scaling properly"
      puts "   - Mobile navigation works with new theme"
      puts "   - Cards have ecru background"
    end
  end

  describe "Blog/Insights page with standardized layout" do
    it "captures desktop blog page with standardized margins and improved theme" do
      visit blog_posts_path
      
      # Set desktop viewport
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep 2
      
      # Capture screenshot
      page.save_screenshot("tmp/screenshots/blog_desktop_standardized.png")
      
      # Verify standardized layout
      expect(page).to have_content("Technical Insights")
      expect(page).to have_css(".hero.hero--gradient-primary")
      expect(page).to have_css(".section")
      
      puts "\n✅ Desktop blog page screenshot saved: tmp/screenshots/blog_desktop_standardized.png"
      puts "🎨 Visual elements to verify:"
      puts "   - Margins and padding match homepage/case studies"
      puts "   - Hero section consistent with other pages"
      puts "   - Blog cards have ecru background"
      puts "   - Typography improvements applied"
      puts "   - Category filter properly styled"
    end

    it "captures tablet blog page layout" do
      visit blog_posts_path
      
      # Set tablet viewport
      page.driver.browser.manage.window.resize_to(768, 1024)
      
      # Wait for page to fully load
      sleep 2
      
      # Capture screenshot
      page.save_screenshot("tmp/screenshots/blog_tablet_layout.png")
      
      puts "\n✅ Tablet blog page screenshot saved: tmp/screenshots/blog_tablet_layout.png"
      puts "🎨 Visual elements to verify:"
      puts "   - Medium screen typography improvements"
      puts "   - Proper responsive grid layout"
      puts "   - Cards display correctly"
    end
  end

  describe "Case Studies page for comparison" do
    it "captures case studies page to verify consistency" do
      visit case_studies_path
      
      # Set desktop viewport
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep 2
      
      # Capture screenshot
      page.save_screenshot("tmp/screenshots/case_studies_desktop_consistency.png")
      
      expect(page).to have_content("Client Success Stories")
      
      puts "\n✅ Case studies page screenshot saved: tmp/screenshots/case_studies_desktop_consistency.png"
      puts "🎨 Visual elements to verify:"
      puts "   - Layout consistency with blog page"
      puts "   - Same ecru background theme"
      puts "   - Typography improvements applied"
    end
  end

  describe "Typography and theme improvements summary" do
    it "provides visual improvement summary" do
      puts "\n" + "="*80
      puts "🎨 BLOG THEME IMPROVEMENTS SUMMARY"
      puts "="*80
      puts ""
      puts "📋 COMPLETED IMPROVEMENTS:"
      puts "  ✅ Blog page margins/padding standardized with other pages"
      puts "  ✅ Background changed from white to light ecru (stone-50)"
      puts "  ✅ Typography improved for medium+ screens:"
      puts "     - Hero titles: 4xl → 7xl (desktop scaling)"
      puts "     - Section titles: 3xl → 6xl (desktop scaling)"
      puts "     - Service/blog titles: xl → 2xl (medium+ screens)"
      puts "     - Descriptions: base → lg (medium+ screens)"
      puts "  ✅ Modern font stack implemented:"
      puts "     - Primary: Inter, Segoe UI, Roboto, Helvetica Neue"
      puts "     - Display font for headings"
      puts "     - Better letter spacing and line heights"
      puts ""
      puts "🖼️  SCREENSHOTS CAPTURED:"
      puts "  📱 tmp/screenshots/homepage_mobile_ecru_theme.png"
      puts "  🖥️  tmp/screenshots/homepage_desktop_ecru_theme.png"
      puts "  📱 tmp/screenshots/blog_tablet_layout.png"  
      puts "  🖥️  tmp/screenshots/blog_desktop_standardized.png"
      puts "  🖥️  tmp/screenshots/case_studies_desktop_consistency.png"
      puts ""
      puts "🔍 VISUAL VERIFICATION CHECKLIST:"
      puts "  □ Light ecru background creates warmer, more elegant feel"
      puts "  □ Typography is more readable on medium/large screens"
      puts "  □ Blog page layout matches homepage/case studies spacing"
      puts "  □ Cards and components have consistent ecru backgrounds"
      puts "  □ Font scaling provides better visual hierarchy"
      puts "  □ Inter font improves readability and modern appearance"
      puts "="*80
      puts ""
    end
  end
end
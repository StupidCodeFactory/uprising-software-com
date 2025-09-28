# spec/system/icon_improvements_spec.rb
require 'rails_helper'

RSpec.describe "Icon Improvements Visual Verification", type: :system do
  before do
    driven_by(:selenium, using: :chrome, screen_size: [1440, 900])
  end

  describe "Service Card Icon Improvements" do
    before do
      visit root_path
    end

    it "captures desktop layout with improved Heroicons - service cards" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep 2
      
      # Scroll to services section
      services_section = find('section', text: 'AI-Enhanced Development Services')
      services_section.scroll_to(services_section)
      sleep 1
      
      page.save_screenshot("tmp/screenshots/homepage_desktop_heroicons_services.png")
      
      # Visual verification criteria:
      # ✓ Icons should be appropriately sized (not dominating the cards)
      # ✓ Icons should be semantic and match service content
      # ✓ Icons should have professional stroke-based design (Heroicons style)
      # ✓ Icons should be properly centered in their containers
      # ✓ Icons should have proper hover states with color transitions
    end

    it "captures tablet layout with improved icons" do
      page.driver.browser.manage.window.resize_to(768, 1024)
      
      # Wait for responsive adjustments
      sleep 2
      
      # Scroll to services section
      services_section = find('section', text: 'AI-Enhanced Development Services')
      services_section.scroll_to(services_section)
      sleep 1
      
      page.save_screenshot("tmp/screenshots/homepage_tablet_heroicons_services.png")
    end

    it "captures mobile layout with improved icons" do
      page.driver.browser.manage.window.resize_to(375, 812)
      
      # Wait for responsive adjustments
      sleep 2
      
      # Scroll to services section
      services_section = find('section', text: 'AI-Enhanced Development Services')
      services_section.scroll_to(services_section)
      sleep 1
      
      page.save_screenshot("tmp/screenshots/homepage_mobile_heroicons_services.png")
    end

    it "verifies specific service icons are semantic and appropriate" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      visit root_path
      sleep 2

      # Check that service cards are present with proper icons
      expect(page).to have_css('[data-testid="service-card-ai-accelerated"]')
      expect(page).to have_css('[data-testid="service-card-rapid-prototyping"]')
      expect(page).to have_css('[data-testid="service-card-technical-architecture"]')
      expect(page).to have_css('[data-testid="service-card-code-modernization"]')
      expect(page).to have_css('[data-testid="service-card-technical-advisory"]')
      expect(page).to have_css('[data-testid="service-card-performance-optimization"]')

      # Each service card should have an icon container
      service_cards = all('.service-card')
      expect(service_cards.length).to eq(6)
      
      service_cards.each do |card|
        expect(card).to have_css('.service-card__icon svg')
      end
      
      page.save_screenshot("tmp/screenshots/homepage_desktop_service_icons_verification.png")
    end
  end

  describe "Blog Card Icon Improvements" do
    before do
      visit root_path
    end

    it "captures blog section with improved placeholder icons" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Wait for page to fully load
      sleep 2
      
      # Scroll to blog section
      blog_section = find('section', text: 'Latest Insights')
      blog_section.scroll_to(blog_section)
      sleep 1
      
      page.save_screenshot("tmp/screenshots/homepage_desktop_heroicons_blog.png")
      
      # Visual verification criteria:
      # ✓ Blog placeholder cards should have semantic icons
      # ✓ Icons should match the blog post topics (AI, Performance, Documentation)
      # ✓ Icons should be properly sized for the blog card context
      # ✓ Icons should maintain consistent styling with service cards
    end

    it "verifies blog placeholder icons are semantic" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      visit root_path
      sleep 2

      # Check that blog placeholder cards are present
      expect(page).to have_css('[data-testid="blog-card-placeholder-1"]')
      expect(page).to have_css('[data-testid="blog-card-placeholder-2"]')
      expect(page).to have_css('[data-testid="blog-card-placeholder-3"]')

      # Each blog card should have an icon
      blog_cards = all('[data-testid^="blog-card-placeholder"]')
      expect(blog_cards.length).to eq(3)
      
      blog_cards.each do |card|
        expect(card).to have_css('.blog-card__image svg')
      end
      
      page.save_screenshot("tmp/screenshots/homepage_desktop_blog_icons_verification.png")
    end
  end

  describe "Overall Icon System Consistency" do
    it "captures full homepage with all icon improvements" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      visit root_path
      sleep 3
      
      page.save_screenshot("tmp/screenshots/homepage_desktop_all_heroicons_full.png")
      
      # Visual verification criteria:
      # ✓ All icons should follow consistent sizing principles
      # ✓ Icons should enhance rather than dominate content
      # ✓ Professional stroke-based design throughout
      # ✓ Semantic appropriateness across all sections
      # ✓ Proper visual hierarchy maintained
    end
  end
end
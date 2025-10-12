require 'rails_helper'

RSpec.describe "Current Color Scheme Analysis", type: :system do
  before do
    driven_by(:selenium, using: :headless_chrome, screen_size: [1440, 900])
  end

  describe "Homepage Color Scheme Documentation" do
    before do
      visit root_path
    end

    it "captures current hero section with problematic gradient" do
      page.save_screenshot("tmp/screenshots/current_hero_gradient.png")
      
      expect(page).to have_css('.hero--gradient-primary')
      expect(page).to have_content('Ship Production-Ready Code')
      
      # Document current issues:
      # - Hero background: from-gray-900 via-blue-900 to-purple-900 looks muddy
      # - Too dark and lacks modern appeal
      # - Gradient transition isn't smooth
    end

    it "captures current alternating section backgrounds" do
      # Scroll to services section
      execute_script("document.querySelector('.services-grid').scrollIntoView()")
      page.save_screenshot("tmp/screenshots/current_section_dark.png")
      
      # Scroll to how we work section  
      execute_script("document.querySelector('.process-grid').scrollIntoView()")
      page.save_screenshot("tmp/screenshots/current_section_light.png")
      
      expect(page).to have_css('.section--dark')
      expect(page).to have_css('.section--light')
      
      # Document current issues:
      # - section--dark: bg-gray-950 is too harsh
      # - section--light: bg-blue-950/60 doesn't provide good contrast
      # - Alternation doesn't look elegant
    end

    it "captures service cards to preserve working colors" do
      execute_script("document.querySelector('.services-grid').scrollIntoView()")
      page.save_screenshot("tmp/screenshots/current_service_cards.png")
      
      expect(page).to have_css('.service-card')
      expect(page).to have_css('.btn-outline')
      
      # Document what works well:
      # - Service card colors: bg-gray-900 border border-gray-800
      # - Blue accents: text-blue-400, bg-blue-600/20
      # - Button outline: border-blue-600 text-blue-600
    end

    it "captures CTA buttons to preserve working colors" do
      # Scroll to hero CTAs
      execute_script("document.querySelector('.hero__cta').scrollIntoView()")
      page.save_screenshot("tmp/screenshots/current_cta_buttons.png")
      
      expect(page).to have_css('.btn-primary')
      expect(page).to have_css('.btn-secondary')
      
      # Document what works well:
      # - Primary CTA: bg-blue-600 hover:bg-blue-700
      # - Secondary CTA: border-gray-600 text-gray-300
      # - Glow effect works well
    end

    it "captures full page for comprehensive analysis" do
      execute_script("window.scrollTo(0, 0)")
      page.save_screenshot("tmp/screenshots/current_full_homepage.png")
      
      # Overall assessment:
      # - Too dark overall, needs lighter modern approach
      # - Hero gradient is the biggest problem
      # - Section alternation needs improvement
      # - Blue accents and CTAs work well and should be preserved
    end
  end

  describe "Mobile Color Scheme" do
    before do
      page.driver.browser.manage.window.resize_to(375, 812)
      visit root_path
    end

    it "captures mobile view of current color scheme" do
      page.save_screenshot("tmp/screenshots/current_mobile_colors.png")
      
      # Mobile-specific color issues:
      # - Dark colors may be too harsh on mobile screens
      # - Need to ensure readability on smaller screens
    end
  end
end
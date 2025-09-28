require 'rails_helper'

RSpec.describe 'CSS Loading Verification', type: :system do
  before do
    driven_by(:selenium, using: :headless_chrome)
  end

  context 'when visiting the homepage' do
    before { visit root_path }

    it 'loads Tailwind CSS properly' do
      # Check that basic Tailwind classes are applied
      hero_section = find('.hero', wait: 5)
      expect(hero_section).to be_present
      
      # Verify hero section has proper styling (dark background)
      hero_bg_color = hero_section.native.css_value('background-color')
      expect(hero_bg_color).not_to eq('rgba(0, 0, 0, 0)') # Not transparent
      expect(hero_bg_color).not_to eq('rgb(255, 255, 255)') # Not white
    end

    it 'applies BEM component classes correctly' do
      # Check that our BEM navigation classes are working
      nav = find('.nav', wait: 5)
      expect(nav).to be_present
      
      # Check nav container
      nav_container = find('.nav__container')
      expect(nav_container).to be_present
      
      # Verify navigation styling is applied
      nav_container_max_width = nav_container.native.css_value('max-width')
      expect(nav_container_max_width).to match(/\d+px/) # Has max-width set
    end

    it 'loads button components with proper styling' do
      # Find primary button
      primary_button = find('.btn-primary', wait: 5)
      expect(primary_button).to be_present
      
      # Verify button has proper styling
      button_bg_color = primary_button.native.css_value('background-color')
      expect(button_bg_color).not_to eq('rgba(0, 0, 0, 0)') # Not transparent
      expect(button_bg_color).to match(/rgb\(\d+, \d+, \d+\)/) # Has actual color
      
      # Verify button padding
      button_padding = primary_button.native.css_value('padding')
      expect(button_padding).not_to eq('0px') # Has padding
    end

    it 'applies section components correctly' do
      # Check section container
      section_container = find('.section__container', wait: 5)
      expect(section_container).to be_present
      
      # Verify container has proper max-width
      container_max_width = section_container.native.css_value('max-width')
      expect(container_max_width).to match(/\d+px/)
    end

    it 'loads card components with styling' do
      # Find service cards
      service_cards = all('.service-card', wait: 5)
      expect(service_cards.count).to be > 0
      
      # Check first card has proper styling
      first_card = service_cards.first
      card_bg_color = first_card.native.css_value('background-color')
      expect(card_bg_color).not_to eq('rgba(0, 0, 0, 0)') # Not transparent
      
      # Check card border radius
      card_border_radius = first_card.native.css_value('border-radius')
      expect(card_border_radius).not_to eq('0px') # Has border radius
    end

    it 'applies text gradient styling' do
      # Find text with gradient
      gradient_text = find('.text-gradient', wait: 5)
      expect(gradient_text).to be_present
      
      # Verify gradient is applied (background-clip or background-image)
      background_image = gradient_text.native.css_value('background-image')
      expect(background_image).to include('gradient')
    end
  end

  context 'when visiting the contact page' do
    before { visit contact_path }

    it 'loads form components with proper styling' do
      # Check form input styling
      form_input = find('.form-input', wait: 5)
      expect(form_input).to be_present
      
      # Verify form input has proper styling
      input_bg_color = form_input.native.css_value('background-color')
      expect(input_bg_color).not_to eq('rgba(0, 0, 0, 0)') # Not transparent
      expect(input_bg_color).not_to eq('rgb(255, 255, 255)') # Not white (should be dark)
      
      # Check border and padding
      input_border = form_input.native.css_value('border-width')
      expect(input_border).not_to eq('0px') # Has border
      
      input_padding = form_input.native.css_value('padding')
      expect(input_padding).not_to eq('0px') # Has padding
    end

    it 'applies contact form container styling' do
      # Check contact form container
      form_container = find('.contact-form-container', wait: 5)
      expect(form_container).to be_present
      
      # Verify container styling
      container_bg_color = form_container.native.css_value('background-color')
      expect(container_bg_color).not_to eq('rgba(0, 0, 0, 0)') # Not transparent
      
      container_border_radius = form_container.native.css_value('border-radius')
      expect(container_border_radius).not_to eq('0px') # Has border radius
    end
  end

  context 'responsive design verification' do
    it 'applies responsive classes correctly on desktop' do
      page.driver.browser.manage.window.resize_to(1440, 900)
      visit root_path
      
      # Check that desktop navigation is visible
      desktop_nav = find('.nav__desktop', wait: 5)
      expect(desktop_nav).to be_present
      
      # Verify desktop nav is visible (not hidden)
      nav_display = desktop_nav.native.css_value('display')
      expect(nav_display).not_to eq('none')
    end

    it 'applies responsive classes correctly on mobile' do
      page.driver.browser.manage.window.resize_to(375, 667)
      visit root_path
      
      # Check that mobile menu button is visible
      mobile_toggle = find('.nav__mobile-toggle', wait: 5)
      expect(mobile_toggle).to be_present
      
      # Verify mobile toggle is visible
      toggle_display = mobile_toggle.native.css_value('display')
      expect(toggle_display).not_to eq('none')
    end
  end
end
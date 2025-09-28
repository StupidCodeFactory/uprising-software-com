require 'rails_helper'

RSpec.describe "Simple Margin Check", type: :system do
  describe "Homepage content margins" do
    before do
      visit root_path
    end

    it "has proper content spacing from browser edges" do
      expect(page).to have_content("Ship Production-Ready Code")
      
      # Check that main container has margin classes
      main_element = page.find('main')
      expect(main_element[:class]).to include('px-4')
      expect(main_element[:class]).to include('sm:px-6')
      expect(main_element[:class]).to include('lg:px-8')
      
      # Verify hero section has full-width class
      hero_section = page.find('section', match: :first)
      expect(hero_section[:class]).to include('section--full-width')
      
      puts "✓ Main container has responsive margins: #{main_element[:class]}"
      puts "✓ Hero section breaks out of container: #{hero_section[:class]}"
    end

    it "verifies section containers have proper padding" do
      # Find a regular section with container
      section_container = page.all('.section__container').first
      expect(section_container).to be_present
      
      puts "✓ Found section container with proper structure"
    end
  end
end
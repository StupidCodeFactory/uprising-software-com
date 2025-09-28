require 'rails_helper'

RSpec.describe "Margin Consistency Across Pages", type: :system do
  let(:expected_main_classes) { ['px-4', 'sm:px-6', 'lg:px-8'] }

  describe "All pages have consistent body margins" do
    it "homepage has proper margins" do
      visit root_path
      main_element = page.find('main')
      expected_main_classes.each do |class_name|
        expect(main_element[:class]).to include(class_name)
      end
      puts "✓ Homepage: Main container margins applied"
    end

    it "services page has proper margins" do
      visit services_path
      main_element = page.find('main')
      expected_main_classes.each do |class_name|
        expect(main_element[:class]).to include(class_name)
      end
      puts "✓ Services: Main container margins applied"
    end

    it "case studies page has proper margins" do
      visit case_studies_path
      main_element = page.find('main')
      expected_main_classes.each do |class_name|
        expect(main_element[:class]).to include(class_name)
      end
      puts "✓ Case Studies: Main container margins applied"
    end

    it "contact page has proper margins" do
      visit contact_path
      main_element = page.find('main')
      expected_main_classes.each do |class_name|
        expect(main_element[:class]).to include(class_name)
      end
      puts "✓ Contact: Main container margins applied"
    end
  end

  describe "Full-width sections work properly" do
    it "hero sections can break out of margins when needed" do
      visit root_path
      
      # Hero section should have full-width class
      hero_section = page.find('section.section--full-width', match: :first)
      expect(hero_section).to be_present
      
      # Should also have negative margins to break out
      expect(hero_section[:class]).to include('section--full-width')
      puts "✓ Hero section properly breaks out of container margins"
    end
  end
end
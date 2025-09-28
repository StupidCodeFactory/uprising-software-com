require 'rails_helper'

RSpec.describe 'Case Studies Container Width', type: :system do
  before do
    driven_by(:selenium, using: :headless_chrome)
  end

  context 'when viewing featured case studies' do
    before { visit case_studies_path }

    it 'ensures featured case studies are properly contained within viewport' do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Find all featured case study containers
      featured_containers = all('.featured-case-study__container', wait: 5)
      expect(featured_containers.count).to be >= 3
      
      featured_containers.each_with_index do |container, index|
        # Get container dimensions and position
        container_location = container.native.location
        container_size = container.native.size
        container_right = container_location.x + container_size.width
        
        # Get viewport width
        viewport_width = page.evaluate_script('window.innerWidth')
        
        # Container should not extend beyond the viewport (with small margin for scrollbar)
        expect(container_right).to be <= (viewport_width + 20), 
          "Featured case study #{index + 1} extends beyond viewport (#{container_right} > #{viewport_width})"
        
        # Container should have reasonable maximum width (not too wide)
        expect(container_size.width).to be <= 1200, 
          "Featured case study #{index + 1} is too wide (#{container_size.width}px > 1200px)"
        
        # Container should be centered (roughly)
        container_center = container_location.x + (container_size.width / 2)
        viewport_center = viewport_width / 2
        center_difference = (container_center - viewport_center).abs
        
        expect(center_difference).to be <= 100,
          "Featured case study #{index + 1} is not centered (difference: #{center_difference}px)"
      end
    end

    it 'ensures metrics layout does not cause overflow' do
      # Find all featured case study metrics sections
      metrics_sections = all('.featured-case-study__metrics', wait: 5)
      
      metrics_sections.each_with_index do |metrics, index|
        # Check that metrics section has proper grid layout
        grid_columns = metrics.native.css_value('grid-template-columns')
        expect(grid_columns.split(' ').count).to eq(3), 
          "Metrics section #{index + 1} should have 3 columns"
        
        # Check that metrics don't overflow their container
        metrics_width = metrics.native.size.width
        parent_width = metrics.find(:xpath, './..').native.size.width
        
        expect(metrics_width).to be <= parent_width,
          "Metrics section #{index + 1} overflows parent container"
      end
    end

    it 'handles tablet viewport properly' do
      page.driver.browser.manage.window.resize_to(768, 1024)
      
      # Check that featured case studies still fit on tablet
      featured_containers = all('.featured-case-study__container', wait: 5)
      viewport_width = page.evaluate_script('window.innerWidth')
      
      featured_containers.each_with_index do |container, index|
        container_location = container.native.location
        container_size = container.native.size
        container_right = container_location.x + container_size.width
        
        expect(container_right).to be <= (viewport_width + 20),
          "Featured case study #{index + 1} extends beyond tablet viewport"
      end
    end

    it 'handles mobile viewport properly' do
      page.driver.browser.manage.window.resize_to(375, 667)
      
      # Check that featured case studies fit on mobile
      featured_containers = all('.featured-case-study__container', wait: 5)
      viewport_width = page.evaluate_script('window.innerWidth')
      
      featured_containers.each_with_index do |container, index|
        container_location = container.native.location
        container_size = container.native.size
        container_right = container_location.x + container_size.width
        
        expect(container_right).to be <= (viewport_width + 10),
          "Featured case study #{index + 1} extends beyond mobile viewport"
        
        # On mobile, check that grid collapses to single column
        grid = container.find('.featured-case-study__grid')
        grid_columns = grid.native.css_value('grid-template-columns')
        
        # Should be single column on mobile (one fraction)
        expect(grid_columns.split(' ').count).to eq(1),
          "Grid should collapse to single column on mobile"
      end
    end
  end
end
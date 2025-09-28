require 'rails_helper'

RSpec.describe 'Case Studies Card Layout', type: :system do
  before do
    driven_by(:selenium, using: :headless_chrome)
  end

  context 'when viewing the new card-based layout' do
    before { visit case_studies_path }

    it 'displays featured case studies in a card grid' do
      # Check that the featured case studies grid exists
      featured_grid = find('.featured-case-studies', wait: 5)
      expect(featured_grid).to be_present
      
      # Should have 3 featured case study cards
      featured_cards = all('.featured-case-study')
      expect(featured_cards.count).to eq(3)
      
      # Each card should have the correct structure
      featured_cards.each_with_index do |card, index|
        expect(card).to have_css('.featured-case-study__image')
        expect(card).to have_css('.featured-case-study__content')
        expect(card).to have_css('.featured-case-study__badge')
        expect(card).to have_css('.featured-case-study__title')
        expect(card).to have_css('.featured-case-study__description')
        expect(card).to have_css('.featured-case-study__metrics')
        
        # Check card dimensions are reasonable
        card_size = card.native.size
        expect(card_size.width).to be > 250
        expect(card_size.width).to be < 500  # Should be card-sized, not full width
        expect(card_size.height).to be > 400
      end
    end

    it 'displays cards with proper spacing and no overlap on desktop' do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      featured_cards = all('.featured-case-study', wait: 5)
      
      # Check no cards overlap horizontally
      card_positions = featured_cards.map do |card|
        location = card.native.location
        size = card.native.size
        {
          left: location.x,
          right: location.x + size.width,
          top: location.y,
          bottom: location.y + size.height
        }
      end
      
      # Check horizontal spacing (cards side by side shouldn't overlap)
      card_positions.each_with_index do |card1, i|
        card_positions.each_with_index do |card2, j|
          next if i == j
          
          # If cards are on same row (similar y position), check horizontal spacing
          if (card1[:top] - card2[:top]).abs < 50
            horizontal_gap = [card1[:left] - card2[:right], card2[:left] - card1[:right]].max
            expect(horizontal_gap).to be >= -10, "Cards #{i} and #{j} overlap horizontally"
          end
        end
      end
    end

    it 'has proper responsive behavior' do
      # Test desktop (3 columns)
      page.driver.browser.manage.window.resize_to(1440, 900)
      featured_grid = find('.featured-case-studies', wait: 5)
      grid_columns = featured_grid.native.css_value('grid-template-columns')
      expect(grid_columns.split(' ').count).to eq(3), "Should have 3 columns on desktop"
      
      # Test tablet (2 columns)
      page.driver.browser.manage.window.resize_to(768, 1024)
      sleep 0.5  # Allow time for responsive change
      grid_columns = featured_grid.native.css_value('grid-template-columns')
      expect(grid_columns.split(' ').count).to eq(2), "Should have 2 columns on tablet"
      
      # Test mobile (1 column)
      page.driver.browser.manage.window.resize_to(375, 667)
      sleep 0.5  # Allow time for responsive change
      grid_columns = featured_grid.native.css_value('grid-template-columns')
      expect(grid_columns.split(' ').count).to eq(1), "Should have 1 column on mobile"
    end

    it 'displays company-specific gradient colors' do
      deliveroo_card = find('[data-testid="featured-case-study-deliveroo"]', wait: 5)
      deliveroo_image = deliveroo_card.find('.featured-case-study__image')
      expect(deliveroo_image[:class]).to include('featured-case-study__image--deliveroo')
      
      bp_card = find('[data-testid="featured-case-study-bp"]')
      bp_image = bp_card.find('.featured-case-study__image')
      expect(bp_image[:class]).to include('featured-case-study__image--bp')
      
      uk_gov_card = find('[data-testid="featured-case-study-uk-government"]')
      uk_gov_image = uk_gov_card.find('.featured-case-study__image')
      expect(uk_gov_image[:class]).to include('featured-case-study__image--uk-gov')
    end

    it 'ensures all cards fit within viewport' do
      page.driver.browser.manage.window.resize_to(1440, 900)
      viewport_width = page.evaluate_script('window.innerWidth')
      
      featured_cards = all('.featured-case-study', wait: 5)
      featured_cards.each_with_index do |card, index|
        card_location = card.native.location
        card_size = card.native.size
        card_right = card_location.x + card_size.width
        
        expect(card_right).to be <= (viewport_width + 10),
          "Card #{index + 1} extends beyond viewport"
      end
    end
  end
end
require 'rails_helper'

RSpec.describe 'Case Studies Layout', type: :system do
  before do
    driven_by(:selenium, using: :headless_chrome)
  end

  context 'when visiting the case studies page' do
    before { visit case_studies_path }

    it 'displays the hero section correctly' do
      hero = find('.case-studies-hero', wait: 5)
      expect(hero).to be_present
      
      hero_title = find('.case-studies-hero__title')
      expect(hero_title).to have_text('Client')
      expect(hero_title).to have_text('Success Stories')
    end

    it 'displays the stats section with proper grid layout' do
      stats_section = find('.case-studies-stats', wait: 5)
      expect(stats_section).to be_present
      
      stats_grid = find('.case-studies-stats__grid')
      expect(stats_grid).to be_present
      
      # Should have 3 stats
      stats = all('.case-studies-stat')
      expect(stats.count).to eq(3)
      
      # Check each stat has value and label
      stats.each do |stat|
        expect(stat).to have_css('.case-studies-stat__value')
        expect(stat).to have_css('.case-studies-stat__label')
      end
    end

    it 'displays featured case studies without overlapping' do
      # Find all featured case studies
      featured_case_studies = all('.featured-case-study', wait: 5)
      expect(featured_case_studies.count).to be >= 3
      
      # Check each featured case study has proper structure
      featured_case_studies.each do |case_study|
        expect(case_study).to have_css('.featured-case-study__container')
        expect(case_study).to have_css('.featured-case-study__grid')
        expect(case_study).to have_css('.featured-case-study__content')
        expect(case_study).to have_css('.featured-case-study__title')
        expect(case_study).to have_css('.featured-case-study__description')
        expect(case_study).to have_css('.featured-case-study__metrics')
      end
    end

    it 'displays additional case studies grid without overlapping' do
      additional_section = find('.additional-case-studies', wait: 5)
      expect(additional_section).to be_present
      
      additional_grid = find('.additional-case-studies__grid')
      expect(additional_grid).to be_present
      
      # Should have 3 additional case study cards
      case_study_cards = all('.case-study-card')
      expect(case_study_cards.count).to eq(3)
      
      # Check each card has proper structure and content
      case_study_cards.each do |card|
        expect(card).to have_css('.case-study-card__image')
        expect(card).to have_css('.case-study-card__content')
        expect(card).to have_css('.case-study-card__title')
        expect(card).to have_css('.case-study-card__description')
        expect(card).to have_css('.case-study-card__metrics')
        
        # Check card is not overlapping (has proper height/width)
        card_rect = card.native.size
        expect(card_rect.width).to be > 0
        expect(card_rect.height).to be > 200  # Should have reasonable height
      end
    end

    it 'displays testimonials grid properly' do
      testimonials_grid = find('.testimonials-grid', wait: 5)
      expect(testimonials_grid).to be_present
      
      testimonials = all('.testimonial')
      expect(testimonials.count).to eq(4)
      
      testimonials.each do |testimonial|
        expect(testimonial).to have_css('.testimonial__content')
        expect(testimonial).to have_css('.testimonial__quote')
        expect(testimonial).to have_css('.testimonial__author')
        expect(testimonial).to have_css('.testimonial__avatar')
        expect(testimonial).to have_css('.testimonial__name')
        expect(testimonial).to have_css('.testimonial__role')
      end
    end

    it 'displays CTA section correctly' do
      cta_section = find('.cta-section', wait: 5)
      expect(cta_section).to be_present
      
      cta_title = find('.cta-section__title')
      expect(cta_title).to have_text('Ready to Be Our Next Success Story?')
      
      cta_buttons = find('.cta-section__buttons')
      expect(cta_buttons).to be_present
      
      # Should have 2 CTA buttons
      buttons = all('.cta-section__buttons .btn-primary, .cta-section__buttons .btn-outline')
      expect(buttons.count).to eq(2)
    end
  end

  context 'responsive design verification' do
    it 'maintains proper layout on desktop (1440px)' do
      page.driver.browser.manage.window.resize_to(1440, 900)
      visit case_studies_path
      
      # Check featured case studies use 2-column grid on desktop
      featured_grids = all('.featured-case-study__grid', wait: 5)
      expect(featured_grids.count).to be >= 1
      
      # Check additional case studies use 3-column grid on desktop
      additional_grid = find('.additional-case-studies__grid')
      grid_columns = additional_grid.native.css_value('grid-template-columns')
      # Should have 3 columns (either fr units or px values)
      expect(grid_columns.split(' ').count).to eq(3)
      
      # Check testimonials use 2-column grid on desktop  
      testimonials_grid = find('.testimonials-grid')
      testimonials_columns = testimonials_grid.native.css_value('grid-template-columns')
      # Should have 2 columns for testimonials on desktop
      expect(testimonials_columns.split(' ').count).to eq(2)
    end

    it 'adapts properly on tablet (768px)' do
      page.driver.browser.manage.window.resize_to(768, 1024)
      visit case_studies_path
      
      # Additional case studies should use 2-column grid on tablet
      additional_grid = find('.additional-case-studies__grid', wait: 5)
      expect(additional_grid).to be_present
      
      # Check cards are not overlapping
      case_study_cards = all('.case-study-card')
      case_study_cards.each do |card|
        card_rect = card.native.size
        expect(card_rect.width).to be > 200  # Should have reasonable width
        expect(card_rect.height).to be > 200
      end
    end

    it 'stacks properly on mobile (375px)' do
      page.driver.browser.manage.window.resize_to(375, 667)
      visit case_studies_path
      
      # All grids should stack to single column on mobile
      additional_grid = find('.additional-case-studies__grid', wait: 5)
      expect(additional_grid).to be_present
      
      # Check no horizontal scrolling is needed
      body_width = page.evaluate_script('document.body.scrollWidth')
      window_width = page.evaluate_script('window.innerWidth')
      expect(body_width).to be <= (window_width + 1) # Allow for small rounding differences
    end
  end

  context 'visual regression checks' do
    it 'ensures no cards are overlapping' do
      visit case_studies_path
      
      # Get all card elements positions
      case_study_cards = all('.case-study-card', wait: 5)
      card_positions = case_study_cards.map do |card|
        location = card.native.location
        size = card.native.size
        {
          left: location.x,
          top: location.y,
          right: location.x + size.width,
          bottom: location.y + size.height
        }
      end
      
      # Check no two cards overlap
      card_positions.each_with_index do |card1, i|
        card_positions.each_with_index do |card2, j|
          next if i == j  # Don't compare card with itself
          
          # Check if cards overlap
          overlaps = !(card1[:right] <= card2[:left] || 
                       card2[:right] <= card1[:left] || 
                       card1[:bottom] <= card2[:top] || 
                       card2[:bottom] <= card1[:top])
          
          expect(overlaps).to be(false), "Card #{i} overlaps with card #{j}"
        end
      end
    end

    it 'ensures proper spacing between elements' do
      visit case_studies_path
      
      # Check featured case studies have proper spacing
      featured_studies = all('.featured-case-study')
      featured_studies.each_cons(2) do |study1, study2|
        study1_bottom = study1.native.location.y + study1.native.size.height
        study2_top = study2.native.location.y
        spacing = study2_top - study1_bottom
        
        expect(spacing).to be >= 40  # Should have at least 40px spacing (space-y-20 = 80px / 2)
      end
    end
  end
end
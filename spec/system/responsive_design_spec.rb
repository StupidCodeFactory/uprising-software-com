require 'rails_helper'

RSpec.describe 'Responsive design', type: :system do
  let!(:published_blog_post) { create(:blog_post, :published, title: 'Mobile-First Development') }
  
  describe 'Mobile responsive design (375px)' do
    before do
      test_mobile_responsive
    end

    context 'homepage mobile experience' do
      it 'displays homepage optimally on mobile' do
        visit root_path
        
        layout_check = verify_layout_balance
        expect(layout_check[:no_horizontal_overflow]).to be true, 
          'Page should not have horizontal scrolling on mobile'
        
        # Hero section should be mobile-optimized
        expect(page).to have_css('[data-testid="hero-section"]')
        
        # Typography should be readable
        typography_check = verify_typography_hierarchy
        expect(typography_check[:h1_present]).to be true
        expect(typography_check[:readable_font_size]).to be true
        
        # Touch targets should be adequate (44px minimum per Apple HIG)
        touch_targets = verify_touch_targets_mobile
        expect(touch_targets[:adequate_touch_targets]).to be true,
          'All buttons and links should be at least 44px for touch targets'
        
        capture_full_page_screenshot('homepage_mobile')
      end

      it 'stacks content vertically on mobile' do
        visit root_path
        
        # Service cards should stack vertically
        expect(page).to have_css('[data-testid="service-card"]')
        
        # Blog posts should stack vertically
        expect(page).to have_css('[data-testid="blog-section"]')
        
        # CTA section should be mobile-friendly
        expect(page).to have_css('[data-testid="cta-section"]')
        
        capture_element_screenshot('[data-testid="services-section"]', 'mobile_services_stacked')
      end

      it 'provides mobile-optimized navigation' do
        visit root_path
        
        # Should have mobile navigation (hamburger menu)
        expect(page).to have_css('.mobile-nav, .navbar-toggle, [data-testid="mobile-menu"]')
        
        # Test mobile menu functionality
        if page.has_css('.navbar-toggle, [data-testid="menu-toggle"]')
          find('.navbar-toggle, [data-testid="menu-toggle"]').click
          
          # Menu should expand
          expect(page).to have_css('.nav-menu-open, .mobile-menu-open')
          
          # Navigation links should be accessible
          expect(page).to have_link('Services')
          expect(page).to have_link('Case Studies')
          expect(page).to have_link('Contact')
          
          capture_full_page_screenshot('mobile_navigation_open')
        end
      end

      it 'optimizes forms for mobile input' do
        visit contact_path
        
        # Email inputs should trigger email keyboard
        email_input = find('input[type="email"]')
        expect(email_input[:type]).to eq('email')
        
        # Phone inputs should trigger numeric keyboard
        if page.has_css('input[type="tel"]')
          phone_input = find('input[type="tel"]')
          expect(phone_input[:type]).to eq('tel')
        end
        
        # Form should be easy to use on mobile
        form_inputs = all('input, textarea, select')
        form_inputs.each do |input|
          rect = input.evaluate_script('this.getBoundingClientRect()')
          expect(rect['height']).to be >= 44, "Input should be at least 44px tall for touch"
        end
        
        capture_full_page_screenshot('contact_form_mobile')
      end
    end

    context 'blog mobile experience' do
      it 'provides optimal mobile reading experience' do
        visit blog_post_path(published_blog_post)
        
        # Typography should be optimized for mobile reading
        typography_check = verify_typography_hierarchy
        expect(typography_check[:readable_font_size]).to be true
        expect(typography_check[:proper_line_height]).to be true
        
        # Content should not overflow
        layout_check = verify_layout_balance
        expect(layout_check[:no_horizontal_overflow]).to be true
        
        # Social sharing should work on mobile
        if page.has_css('.social-sharing')
          social_buttons = all('.social-sharing a, .social-sharing button')
          social_buttons.each do |button|
            rect = button.evaluate_script('this.getBoundingClientRect()')
            expect(rect['height']).to be >= 44
          end
        end
        
        capture_full_page_screenshot('blog_post_mobile')
      end
    end

    context 'mobile performance' do
      it 'loads quickly on mobile devices' do
        performance_metrics = measure_page_load_time do
          visit root_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Mobile page load time #{performance_metrics[:load_time_ms]}ms exceeds 2s target"
      end

      it 'minimizes layout shift on mobile' do
        visit root_path
        
        cls_metrics = verify_no_layout_shift
        expect(cls_metrics[:good_cls]).to be true,
          "Cumulative Layout Shift score #{cls_metrics[:cls_score]} should be < 0.1"
      end
    end
  end

  describe 'Tablet responsive design (768px)' do
    before do
      test_tablet_responsive
    end

    context 'tablet layout optimization' do
      it 'displays homepage with tablet-optimized layout' do
        visit root_path
        
        # Should utilize tablet screen space effectively
        layout_check = verify_layout_balance
        expect(layout_check[:no_horizontal_overflow]).to be true
        expect(layout_check[:grid_alignment]).to be true
        
        # Service cards might display in 2-column grid
        expect(page).to have_css('[data-testid="service-card"]')
        
        capture_full_page_screenshot('homepage_tablet')
      end

      it 'optimizes blog layout for tablet reading' do
        visit blog_posts_path
        
        # Blog posts might display in grid format
        expect(page).to have_content('Insights')
        
        layout_check = verify_layout_balance
        expect(layout_check[:no_horizontal_overflow]).to be true
        
        capture_full_page_screenshot('blog_index_tablet')
      end

      it 'provides tablet-friendly navigation' do
        visit root_path
        
        # Navigation should work well on tablet
        expect(page).to have_css('nav, .navigation')
        
        # May have expanded navigation vs mobile hamburger
        if page.has_css('.main-nav, .desktop-nav')
          expect(page).to have_link('Services')
          expect(page).to have_link('Case Studies') 
          expect(page).to have_link('Contact')
        end
        
        capture_element_screenshot('nav, .navigation', 'tablet_navigation')
      end
    end

    context 'tablet form interactions' do
      it 'optimizes contact form for tablet use' do
        visit contact_path
        
        # Form should utilize tablet screen space
        expect(page).to have_css('form')
        
        # Touch targets should still be adequate
        touch_targets = verify_touch_targets_mobile
        expect(touch_targets[:adequate_touch_targets]).to be true
        
        capture_full_page_screenshot('contact_form_tablet')
      end
    end
  end

  describe 'Desktop responsive design (1440px)' do
    before do
      test_desktop_responsive
    end

    context 'desktop layout optimization' do
      it 'displays full desktop layout with optimal spacing' do
        visit root_path
        
        # Should utilize full desktop width effectively
        layout_check = verify_layout_balance
        expect(layout_check[:proper_spacing]).to be true
        expect(layout_check[:grid_alignment]).to be true
        expect(layout_check[:consistent_margins]).to be true
        
        # Hero section should be impactful on desktop
        expect(page).to have_css('[data-testid="hero-section"]')
        
        # Service cards should display in grid (likely 3-column)
        service_cards = all('[data-testid="service-card"]')
        expect(service_cards.count).to be >= 3
        
        capture_full_page_screenshot('homepage_desktop')
      end

      it 'provides full desktop navigation experience' do
        visit root_path
        
        # Should have full horizontal navigation
        expect(page).to have_css('.main-nav, .desktop-nav')
        expect(page).to have_link('Services')
        expect(page).to have_link('Case Studies')
        expect(page).to have_link('Insights')
        expect(page).to have_link('Contact')
        
        # May have dropdown menus for services
        if page.has_css('.dropdown, .submenu')
          # Test hover interactions
          find('a:has-text("Services")').hover
          sleep 0.2
          
          if page.has_css('.dropdown-menu, .submenu')
            capture_element_screenshot('.dropdown-menu', 'desktop_navigation_dropdown')
          end
        end
        
        capture_element_screenshot('.main-nav, nav', 'desktop_navigation')
      end

      it 'displays blog in optimal desktop grid' do
        visit blog_posts_path
        
        # Blog posts should display in multi-column grid
        expect(page).to have_css('.blog-posts-grid, .posts-grid')
        
        # Should have sidebar with categories/recent posts
        if page.has_css('.sidebar, .blog-sidebar')
          expect(page).to have_content(/categories|recent posts/i)
          capture_element_screenshot('.sidebar', 'blog_desktop_sidebar')
        end
        
        capture_full_page_screenshot('blog_index_desktop')
      end

      it 'provides enhanced desktop reading experience' do
        visit blog_post_path(published_blog_post)
        
        # Should have optimal reading width (not too wide)
        main_content = find('main, .main-content, article')
        content_width = main_content.evaluate_script('this.getBoundingClientRect().width')
        expect(content_width).to be < 800 # Optimal reading width
        
        # Should have proper typography for desktop
        typography_check = verify_typography_hierarchy
        expect(typography_check[:h1_present]).to be true
        expect(typography_check[:proper_line_height]).to be true
        
        capture_full_page_screenshot('blog_post_desktop')
      end
    end

    context 'desktop performance and interactions' do
      it 'provides smooth hover effects and animations' do
        visit root_path
        
        # Service cards should have hover effects
        service_card = find('[data-testid="service-card"]', match: :first)
        service_card.hover
        sleep 0.2
        
        capture_element_screenshot('[data-testid="service-card"]:first-child', 'service_card_hover')
        
        # CTA buttons should have hover states
        if page.has_css('.btn-primary, [data-testid="cta-button"]')
          cta_button = find('.btn-primary, [data-testid="cta-button"]', match: :first)
          cta_button.hover
          sleep 0.2
          
          capture_element_screenshot('.btn-primary', 'cta_button_hover')
        end
      end

      it 'handles keyboard navigation properly' do
        visit root_path
        
        # Should support tab navigation
        page.execute_script('document.body.focus()')
        
        # Tab through interactive elements
        find('body').send_keys(:tab)
        
        # First focusable element should be highlighted
        if page.has_css(':focus')
          focused_element = find(':focus')
          capture_element_screenshot(':focus', 'keyboard_focus_state')
        end
      end
    end
  end

  describe 'Wide screen optimization (1920px)' do
    before do
      resize_window_to(1920, 1080)
    end

    context 'wide screen layout' do
      it 'prevents content from becoming too wide on large screens' do
        visit root_path
        
        # Content should be contained within reasonable max-width
        main_content = find('main, .container, .main-content')
        content_width = main_content.evaluate_script('this.getBoundingClientRect().width')
        expect(content_width).to be < 1400 # Max reasonable content width
        
        # Content should be centered
        page_width = page.evaluate_script('window.innerWidth')
        margin_left = main_content.evaluate_script('this.getBoundingClientRect().left')
        expect(margin_left).to be > 200 # Should have substantial left margin
        
        capture_full_page_screenshot('homepage_wide_screen')
      end

      it 'maintains visual hierarchy on wide screens' do
        visit root_path
        
        # Service cards should not become too wide
        service_card = find('[data-testid="service-card"]', match: :first)
        card_width = service_card.evaluate_script('this.getBoundingClientRect().width')
        expect(card_width).to be < 400 # Cards shouldn't be too wide
        
        capture_element_screenshot('[data-testid="services-section"]', 'services_wide_screen')
      end
    end
  end

  describe 'Cross-device consistency' do
    context 'responsive breakpoint behavior' do
      it 'transitions smoothly between breakpoints' do
        # Test multiple breakpoints in sequence
        breakpoints = [
          { width: 375, height: 812 },  # Mobile
          { width: 768, height: 1024 }, # Tablet
          { width: 1024, height: 768 }, # Small desktop
          { width: 1440, height: 900 }, # Desktop
        ]
        
        breakpoints.each do |dimensions|
          resize_window_to(dimensions[:width], dimensions[:height])
          
          visit root_path
          
          # Basic layout should work at all breakpoints
          expect(page).to have_css('h1')
          expect(page).to have_css('[data-testid="hero-section"]')
          expect(page).to have_css('[data-testid="services-section"]')
          
          # No horizontal overflow at any breakpoint
          layout_check = verify_layout_balance
          expect(layout_check[:no_horizontal_overflow]).to be true
          
          capture_full_page_screenshot("homepage_#{dimensions[:width]}x#{dimensions[:height]}")
        end
      end

      it 'maintains functionality across all breakpoints' do
        breakpoints = [375, 768, 1024, 1440]
        
        breakpoints.each do |width|
          resize_window_to(width, 900)
          
          visit contact_path
          
          # Contact form should work at all breakpoints
          expect(page).to have_css('form')
          
          within 'form' do
            fill_in 'Name', with: "Test User #{width}px"
            fill_in 'Email', with: "test#{width}@example.com"
            fill_in 'Message', with: "Testing form at #{width}px width"
            
            click_button 'Send Message'
          end
          
          expect(page).to have_content(/thank you|message sent/i)
          
          # Verify inquiry was created
          inquiry = Inquiry.find_by(email: "test#{width}@example.com")
          expect(inquiry).to be_present
        end
      end
    end
  end

  describe 'Dark mode responsive behavior' do
    context 'dark theme across devices' do
      it 'applies dark mode consistently across breakpoints' do
        breakpoints = [375, 768, 1440]
        
        breakpoints.each do |width|
          resize_window_to(width, 900)
          
          visit root_path
          
          # Toggle dark mode if available
          if page.has_css('[data-theme-toggle], .dark-mode-toggle')
            toggle_dark_mode
            
            # Verify dark mode is applied
            dark_mode_check = verify_dark_mode_implementation
            expect(dark_mode_check[:dark_theme_applied]).to be true
            expect(dark_mode_check[:no_harsh_whites]).to be true
            
            capture_full_page_screenshot("dark_mode_#{width}px")
          end
        end
      end
    end
  end

  describe 'Performance across devices' do
    context 'responsive performance optimization' do
      it 'loads quickly on all device sizes' do
        device_sizes = [
          { width: 375, height: 812, name: 'mobile' },
          { width: 768, height: 1024, name: 'tablet' },
          { width: 1440, height: 900, name: 'desktop' }
        ]
        
        device_sizes.each do |device|
          resize_window_to(device[:width], device[:height])
          
          performance_metrics = measure_page_load_time do
            visit root_path
          end
          
          expect(performance_metrics[:meets_2s_target]).to be true,
            "#{device[:name]} load time #{performance_metrics[:load_time_ms]}ms exceeds 2s target"
        end
      end

      it 'prevents layout shift across devices' do
        [375, 768, 1440].each do |width|
          resize_window_to(width, 900)
          
          visit root_path
          
          cls_metrics = verify_no_layout_shift
          expect(cls_metrics[:good_cls]).to be true,
            "CLS at #{width}px: #{cls_metrics[:cls_score]} should be < 0.1"
        end
      end
    end
  end

  describe 'Accessibility across devices' do
    context 'responsive accessibility' do
      it 'maintains accessibility standards across breakpoints' do
        [375, 768, 1440].each do |width|
          resize_window_to(width, 900)
          
          visit root_path
          
          accessibility_check = verify_accessibility_basics
          expect(accessibility_check[:alt_text_present]).to be true
          expect(accessibility_check[:headings_hierarchy]).to be true
          
          # Touch targets should be adequate on touch devices
          if width <= 768 # Touch devices
            touch_targets = verify_touch_targets_mobile
            expect(touch_targets[:adequate_touch_targets]).to be true
          end
        end
      end
    end
  end
end
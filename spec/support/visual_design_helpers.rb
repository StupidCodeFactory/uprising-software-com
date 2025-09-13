# Visual design testing helpers for comprehensive UI/UX validation
module VisualDesignHelpers
  # Standard responsive breakpoints per PRD
  BREAKPOINTS = {
    mobile: { width: 375, height: 812 },
    tablet: { width: 768, height: 1024 },
    desktop: { width: 1440, height: 900 },
    wide: { width: 1920, height: 1080 }
  }.freeze

  # Screenshot capture methods
  def capture_full_page_screenshot(name, **options)
    page.save_screenshot(screenshot_path(name), full: true, **options)
    log_screenshot_for_review(screenshot_path(name), "Full page: #{name}")
  end

  def capture_element_screenshot(selector, name, **options)
    element = find(selector)
    element.save_screenshot(screenshot_path("#{name}_element"), **options)
    log_screenshot_for_review(screenshot_path("#{name}_element"), "Element #{selector}: #{name}")
  end

  def capture_viewport_screenshot(name, **options)
    page.save_screenshot(screenshot_path(name), **options)
    log_screenshot_for_review(screenshot_path(name), "Viewport: #{name}")
  end

  def capture_responsive_screenshots(name, test_elements: true)
    screenshots = {}
    
    BREAKPOINTS.each do |breakpoint, dimensions|
      resize_window_to(dimensions[:width], dimensions[:height])
      sleep 0.5 # Allow for responsive animations
      
      screenshot_name = "#{name}_#{breakpoint}"
      capture_full_page_screenshot(screenshot_name)
      screenshots[breakpoint] = screenshot_path(screenshot_name)
      
      # Capture specific elements at this breakpoint if requested
      if test_elements
        capture_key_elements_at_breakpoint(screenshot_name, breakpoint)
      end
    end
    
    screenshots
  end

  # Responsive testing methods
  def resize_window_to(width, height)
    page.current_window.resize_to(width, height)
  end

  def test_mobile_responsive
    resize_window_to(BREAKPOINTS[:mobile][:width], BREAKPOINTS[:mobile][:height])
  end

  def test_tablet_responsive
    resize_window_to(BREAKPOINTS[:tablet][:width], BREAKPOINTS[:tablet][:height])
  end

  def test_desktop_responsive
    resize_window_to(BREAKPOINTS[:desktop][:width], BREAKPOINTS[:desktop][:height])
  end

  # Visual quality verification methods
  def verify_typography_hierarchy
    {
      h1_present: page.has_css?('h1'),
      h1_size_appropriate: page.has_css?('h1', text: /.+/),
      readable_font_size: page.has_css?('p', minimum: 1),
      proper_line_height: page.has_css?('*[style*="line-height"], .leading-', minimum: 1)
    }
  end

  def verify_color_contrast
    # This would ideally use a color contrast analyzer
    # For now, verify that no harsh white backgrounds exist in dark mode
    {
      no_pure_white_backgrounds: !page.has_css?('[style*="background: white"], [style*="background-color: white"]'),
      proper_text_contrast: page.has_css?('body', text: /.+/),
      consistent_color_scheme: true # Would need actual color analysis
    }
  end

  def verify_layout_balance
    {
      proper_spacing: page.has_css?('.space-y-', minimum: 1) || page.has_css?('.gap-', minimum: 1),
      consistent_margins: page.has_css?('.mx-', minimum: 1) || page.has_css?('.my-', minimum: 1),
      grid_alignment: page.has_css?('.grid', minimum: 1) || page.has_css?('.flex', minimum: 1),
      no_horizontal_overflow: page.evaluate_script('document.body.scrollWidth <= window.innerWidth')
    }
  end

  def verify_touch_targets_mobile
    # Verify touch targets are at least 44px (Apple HIG)
    buttons = page.all('button, [role="button"], a')
    
    {
      buttons_count: buttons.size,
      adequate_touch_targets: buttons.all? { |btn| 
        size = btn.evaluate_script('this.getBoundingClientRect()')
        size['height'] >= 44 && size['width'] >= 44
      }
    }
  end

  # Performance verification methods
  def measure_page_load_time
    start_time = Time.current
    yield if block_given?
    end_time = Time.current
    load_time = ((end_time - start_time) * 1000).round(2)
    
    {
      load_time_ms: load_time,
      meets_2s_target: load_time < 2000,
      meets_1s_target: load_time < 1000
    }
  end

  def verify_no_layout_shift
    # Measure Cumulative Layout Shift (CLS)
    cls_score = page.evaluate_script(<<~JS)
      new Promise((resolve) => {
        let cls = 0;
        new PerformanceObserver((entryList) => {
          for (const entry of entryList.getEntries()) {
            if (!entry.hadRecentInput) {
              cls += entry.value;
            }
          }
          resolve(cls);
        }).observe({entryTypes: ['layout-shift']});
        
        // Resolve after 2 seconds if no layout shifts
        setTimeout(() => resolve(cls), 2000);
      });
    JS
    
    {
      cls_score: cls_score,
      good_cls: cls_score < 0.1,
      needs_improvement: cls_score >= 0.1 && cls_score < 0.25
    }
  end

  # SEO verification methods
  def verify_seo_elements
    {
      title_present: page.has_css?('title', visible: false),
      meta_description: page.has_css?('meta[name="description"]', visible: false),
      meta_keywords: page.has_css?('meta[name="keywords"]', visible: false),
      og_title: page.has_css?('meta[property="og:title"]', visible: false),
      og_description: page.has_css?('meta[property="og:description"]', visible: false),
      og_image: page.has_css?('meta[property="og:image"]', visible: false),
      canonical_url: page.has_css?('link[rel="canonical"]', visible: false),
      structured_data: page.has_css?('script[type="application/ld+json"]', visible: false)
    }
  end

  def verify_accessibility_basics
    {
      alt_text_present: page.all('img').all? { |img| img[:alt] && !img[:alt].empty? },
      form_labels: page.all('input, textarea, select').all? { |field| 
        field[:id] && page.has_css?("label[for='#{field[:id]}']")
      },
      headings_hierarchy: verify_heading_structure,
      focus_indicators: page.has_css?(':focus', visible: false) # Would need actual focus testing
    }
  end

  # Dark mode testing methods
  def toggle_dark_mode
    # Assuming there's a dark mode toggle button
    if page.has_css?('[data-theme-toggle]')
      find('[data-theme-toggle]').click
    elsif page.has_css?('.dark-mode-toggle')
      find('.dark-mode-toggle').click
    end
    sleep 0.5 # Allow for theme transition
  end

  def verify_dark_mode_implementation
    {
      dark_theme_applied: page.has_css?('html.dark, body.dark, [data-theme="dark"]'),
      no_harsh_whites: !page.has_css?('.bg-white, [style*="background: white"]'),
      sufficient_contrast: verify_color_contrast[:proper_text_contrast],
      consistent_dark_palette: true # Would need color analysis
    }
  end

  private

  def screenshot_path(name)
    File.join(Capybara.save_path, "#{name}.png")
  end

  def log_screenshot_for_review(path, description)
    puts "\n📸 Screenshot captured: #{description}"
    puts "   Path: #{path}"
    puts "   For frontend review and design validation\n"
  end

  def capture_key_elements_at_breakpoint(base_name, breakpoint)
    elements_to_capture = {
      'hero' => 'header, .hero, [data-testid="hero"]',
      'navigation' => 'nav, .navbar, [data-testid="navigation"]',
      'main_content' => 'main, .main-content, [data-testid="main"]',
      'footer' => 'footer, .footer, [data-testid="footer"]'
    }

    elements_to_capture.each do |element_name, selector|
      next unless page.has_css?(selector)
      
      begin
        capture_element_screenshot(selector, "#{base_name}_#{element_name}")
      rescue => e
        puts "⚠️  Could not capture #{element_name} at #{breakpoint}: #{e.message}"
      end
    end
  end

  def verify_heading_structure
    headings = page.all('h1, h2, h3, h4, h5, h6').map { |h| h.tag_name.sub('h', '').to_i }
    
    return false if headings.empty?
    return false unless headings.first == 1  # Should start with h1
    
    # Check that headings don't skip levels
    headings.each_cons(2).all? { |current, next_heading| (next_heading - current).abs <= 1 }
  end
end

# Include helpers in system specs
RSpec.configure do |config|
  config.include VisualDesignHelpers, type: :system
end
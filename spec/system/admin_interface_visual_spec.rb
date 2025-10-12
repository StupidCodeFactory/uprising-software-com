require 'rails_helper'

RSpec.describe "Admin Interface Visual Design", type: :system do
  let!(:user) { create(:user, email: "admin@uprisingsoftware.com") }
  let!(:blog_posts) do
    [
      create(:blog_post, title: "AI in Software Development", status: "published", views_count: 1250),
      create(:blog_post, title: "Technical Deep Dive", status: "draft", views_count: 0),
      create(:blog_post, title: "Industry Best Practices", status: "published", views_count: 850)
    ]
  end

  before do
    # For visual testing purposes, bypass authentication
    # This allows us to capture screenshots of the admin interface
    allow_any_instance_of(Admin::BaseController).to receive(:ensure_admin_access!).and_return(true)
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
    allow_any_instance_of(ApplicationController).to receive(:user_signed_in?).and_return(true)
  end

  describe "Admin Dashboard Design" do
    before do
      visit admin_root_path
    end

    it "captures desktop dashboard layout for design review" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/admin_dashboard_desktop.png", full: true)

      # Visual checks to perform:
      # - Navigation header properly styled with BEM classes
      # - Stats cards arranged in neat grid with proper spacing
      # - Color scheme consistent with main site but distinct for admin area
      # - Typography hierarchy clear (title > subtitle > card labels)
      # - Icons properly aligned and colored
      # - Action buttons prominently displayed
      # - Footer properly positioned
    end

    it "captures mobile dashboard layout for responsive review" do
      page.driver.browser.manage.window.resize_to(375, 812)
      page.save_screenshot("tmp/screenshots/admin_dashboard_mobile.png", full: true)

      # Visual checks:
      # - Stats cards stack vertically on mobile
      # - Navigation collapses to hamburger menu
      # - Content cards stack properly
      # - Touch targets adequately sized (44px minimum)
      # - Typography remains readable at smaller sizes
    end

    it "captures dashboard with hover states" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Test hover states on action buttons
      find(".admin-btn--primary").hover
      page.save_screenshot("tmp/screenshots/admin_dashboard_hover_states.png", full: true)

      # Visual checks:
      # - Hover effects work on buttons
      # - Cards have subtle hover animations
      # - Navigation links highlight on hover
      # - No jarring transitions or color changes
    end
  end

  describe "Blog Posts Management Design" do
    before do
      visit admin_blog_posts_path
    end

    it "captures blog posts list desktop layout" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/admin_blog_posts_desktop.png", full: true)

      # Visual checks:
      # - Data table clean and scannable
      # - Status indicators clearly visible (green for published, yellow for draft)
      # - Action buttons aligned and properly spaced
      # - Filter controls intuitive and accessible
      # - Typography maintains hierarchy throughout
      # - Consistent spacing and alignment
    end

    it "captures blog posts list mobile layout" do
      page.driver.browser.manage.window.resize_to(375, 812)
      page.save_screenshot("tmp/screenshots/admin_blog_posts_mobile.png", full: true)

      # Visual checks:
      # - Table responsively stacks on mobile
      # - Important information remains visible
      # - Actions accessible without horizontal scroll
      # - Filter controls remain usable
    end

    it "captures filters and empty state" do
      # Test empty state by visiting with no posts
      BlogPost.destroy_all
      visit admin_blog_posts_path
      
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/admin_blog_posts_empty_state.png", full: true)

      # Visual checks:
      # - Empty state is welcoming and actionable
      # - Icon and typography hierarchy clear
      # - Call-to-action button prominent
      # - Overall design maintains professional appearance
    end
  end

  describe "Admin Navigation Design" do
    it "captures navigation across different pages" do
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Dashboard
      visit admin_root_path
      page.save_screenshot("tmp/screenshots/admin_nav_dashboard.png", full: true)
      
      # Blog Posts
      visit admin_blog_posts_path
      page.save_screenshot("tmp/screenshots/admin_nav_blog_posts.png", full: true)

      # Visual checks:
      # - Active navigation states clearly indicated
      # - Branding consistent across pages
      # - User menu/actions properly positioned
      # - Logo treatment appropriate for admin area
      # - View Site link clearly accessible
    end

    it "captures mobile navigation behavior" do
      page.driver.browser.manage.window.resize_to(375, 812)
      
      visit admin_root_path
      
      # Test mobile menu
      find("[data-testid='admin-mobile-menu-toggle']").click
      page.save_screenshot("tmp/screenshots/admin_nav_mobile_expanded.png", full: true)

      # Visual checks:
      # - Mobile menu slides in smoothly
      # - Navigation items properly stacked
      # - All functionality accessible
      # - Overlay/background treatment appropriate
    end
  end

  describe "Admin Form Design" do
    it "captures new blog post form layout" do
      visit new_admin_blog_post_path
      
      page.driver.browser.manage.window.resize_to(1440, 900)
      page.save_screenshot("tmp/screenshots/admin_new_blog_post_desktop.png", full: true)

      # Visual checks:
      # - Form layout clean and organized
      # - Lexxy editor properly integrated
      # - Form controls consistently styled
      # - Save/cancel actions clearly differentiated
      # - Error states handle gracefully
    end
  end

  describe "Visual Regression Testing" do
    it "compares current admin interface with baseline" do
      # This would be where we'd implement visual regression testing
      # by comparing captured screenshots with baseline images
      
      # For now, we'll just ensure screenshots are captured
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Capture key admin pages
      visit admin_root_path
      page.save_screenshot("tmp/screenshots/admin_baseline_dashboard.png", full: true)
      
      visit admin_blog_posts_path  
      page.save_screenshot("tmp/screenshots/admin_baseline_blog_posts.png", full: true)

      # In a real implementation, we'd use tools like:
      # - Capybara::Screenshot for automatic screenshot comparison
      # - Percy.io for visual testing service
      # - Wraith for responsive screenshot comparison
    end
  end

  describe "Performance and Accessibility" do
    it "verifies admin interface loads quickly" do
      start_time = Time.current
      visit admin_root_path
      load_time = Time.current - start_time
      
      expect(load_time).to be < 2.0 # Should load in under 2 seconds
      
      # Capture performance screenshot
      page.save_screenshot("tmp/screenshots/admin_performance_test.png", full: true)
    end

    it "verifies accessibility features" do
      visit admin_root_path
      page.driver.browser.manage.window.resize_to(1440, 900)
      
      # Test keyboard navigation
      page.find('body').send_keys(:tab)
      page.save_screenshot("tmp/screenshots/admin_accessibility_focus.png", full: true)

      # Visual checks for accessibility:
      # - Focus indicators visible and clear
      # - Color contrast meets WCAG AA standards
      # - Text remains readable when zoomed to 200%
      # - Interactive elements have adequate touch targets
    end
  end

  # Helper method to create realistic test data
  def create_realistic_test_data
    categories = [:ai_development, :technical_guides, :best_practices, :case_studies]
    
    10.times do |i|
      create(:blog_post,
        title: "Test Blog Post #{i + 1}",
        category: categories.sample,
        status: ['published', 'draft', 'archived'].sample,
        views_count: rand(100..2000),
        reading_time: rand(3..15),
        created_at: rand(30.days).seconds.ago
      )
    end
  end

end
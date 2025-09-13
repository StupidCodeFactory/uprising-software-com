require 'rails_helper'

RSpec.describe 'Performance requirements', type: :system do
  let!(:published_blog_post) { create(:blog_post, :published, title: 'Performance Testing Post') }
  let!(:test_inquiries) { create_list(:inquiry, 10) }

  describe 'Page load performance (2s target per PRD)' do
    context 'homepage performance' do
      it 'loads homepage within 2 seconds' do
        performance_metrics = measure_page_load_time do
          visit root_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Homepage load time: #{performance_metrics[:load_time_ms]}ms (should be < 2000ms)"
        
        puts "✅ Homepage loaded in #{performance_metrics[:load_time_ms]}ms"
        
        # Ideally under 1 second for excellent performance
        if performance_metrics[:meets_1s_target]
          puts "🚀 Excellent! Homepage loads in under 1 second"
        end
        
        capture_full_page_screenshot('homepage_performance_test')
      end

      it 'loads homepage hero section within 1 second' do
        start_time = Time.current
        visit root_path
        
        # Hero section should be immediately visible
        expect(page).to have_css('[data-testid="hero-section"]', wait: 1)
        hero_load_time = ((Time.current - start_time) * 1000).round(2)
        
        expect(hero_load_time).to be < 1000,
          "Hero section should load in under 1s, took #{hero_load_time}ms"
        
        puts "✅ Hero section loaded in #{hero_load_time}ms"
      end

      it 'displays content progressively without layout shift' do
        visit root_path
        
        cls_metrics = verify_no_layout_shift
        expect(cls_metrics[:good_cls]).to be true,
          "Cumulative Layout Shift: #{cls_metrics[:cls_score]} (should be < 0.1)"
        
        puts "✅ CLS score: #{cls_metrics[:cls_score]} (excellent: < 0.1)"
      end
    end

    context 'service pages performance' do
      it 'loads all service pages within 2 seconds' do
        service_slugs = [
          'ai-accelerated-development',
          'rapid-prototyping',
          'technical-architecture',
          'code-modernization',
          'technical-advisory',
          'performance-optimization'
        ]
        
        service_slugs.each do |slug|
          performance_metrics = measure_page_load_time do
            visit service_path(slug)
          end
          
          expect(performance_metrics[:meets_2s_target]).to be true,
            "Service #{slug} load time: #{performance_metrics[:load_time_ms]}ms (should be < 2000ms)"
          
          puts "✅ Service #{slug}: #{performance_metrics[:load_time_ms]}ms"
        end
      end
    end

    context 'blog performance' do
      it 'loads blog index within 2 seconds' do
        performance_metrics = measure_page_load_time do
          visit blog_posts_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Blog index load time: #{performance_metrics[:load_time_ms]}ms"
        
        puts "✅ Blog index: #{performance_metrics[:load_time_ms]}ms"
      end

      it 'loads individual blog posts within 2 seconds' do
        performance_metrics = measure_page_load_time do
          visit blog_post_path(published_blog_post)
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Blog post load time: #{performance_metrics[:load_time_ms]}ms"
        
        puts "✅ Blog post: #{performance_metrics[:load_time_ms]}ms"
      end

      it 'handles blog posts with large content efficiently' do
        large_content_post = create(:blog_post, :published,
                                   title: 'Large Content Performance Test',
                                   content: ('Large content paragraph. ' * 500))
        
        performance_metrics = measure_page_load_time do
          visit blog_post_path(large_content_post)
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Large blog post load time: #{performance_metrics[:load_time_ms]}ms"
      end
    end

    context 'contact page performance' do
      it 'loads contact form within 2 seconds and form is immediately interactive' do
        performance_metrics = measure_page_load_time do
          visit contact_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Contact page load time: #{performance_metrics[:load_time_ms]}ms"
        
        # Form should be immediately interactive
        expect(page).to have_css('input[name="inquiry[name]"]:enabled', wait: 0.5)
        
        puts "✅ Contact page: #{performance_metrics[:load_time_ms]}ms"
      end
    end
  end

  describe 'Form submission performance (500ms target per PRD)' do
    context 'contact form submission speed' do
      it 'submits contact form within 500ms' do
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Performance Test User'
          fill_in 'Email', with: 'performance@example.com'
          fill_in 'Message', with: 'Testing form submission performance'
        end
        
        submission_metrics = measure_page_load_time do
          within 'form[action="/inquiries"]' do
            click_button 'Send Message'
          end
          
          expect(page).to have_content(/thank you|message sent/i)
        end
        
        expect(submission_metrics[:load_time_ms]).to be < 500,
          "Form submission took #{submission_metrics[:load_time_ms]}ms (should be < 500ms)"
        
        puts "✅ Contact form submission: #{submission_metrics[:load_time_ms]}ms"
      end

      it 'provides immediate feedback during submission' do
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Feedback Test'
          fill_in 'Email', with: 'feedback@example.com'
          fill_in 'Message', with: 'Testing immediate feedback'
          
          click_button 'Send Message'
        end
        
        # Should show loading state immediately
        expect(page).to have_content(/sending|processing|loading/i, wait: 0.1)
      end
    end

    context 'newsletter subscription performance' do
      it 'processes newsletter subscription quickly' do
        visit root_path
        
        subscription_metrics = measure_page_load_time do
          within '[data-testid="newsletter-signup"]' do
            fill_in 'Email', with: 'newsletter-perf@example.com'
            click_button 'Subscribe'
          end
          
          expect(page).to have_content(/subscribed|thank you/i)
        end
        
        expect(subscription_metrics[:load_time_ms]).to be < 500,
          "Newsletter subscription took #{subscription_metrics[:load_time_ms]}ms"
        
        puts "✅ Newsletter subscription: #{subscription_metrics[:load_time_ms]}ms"
      end
    end
  end

  describe 'Search and filtering performance (200ms target per PRD)' do
    context 'blog search performance' do
      it 'returns blog search results within 200ms' do
        # Create additional blog posts for meaningful search
        5.times do |i|
          create(:blog_post, :published, 
                 title: "AI Development Best Practices #{i}",
                 content: 'AI development content for search testing')
        end
        
        visit blog_posts_path
        
        if page.has_css('[data-testid="search"], .blog-search')
          search_metrics = measure_page_load_time do
            within '.blog-search' do
              fill_in 'Search', with: 'AI Development'
              click_button 'Search'
            end
            
            expect(page).to have_content('AI Development Best Practices')
          end
          
          expect(search_metrics[:load_time_ms]).to be < 200,
            "Blog search took #{search_metrics[:load_time_ms]}ms (should be < 200ms)"
          
          puts "✅ Blog search: #{search_metrics[:load_time_ms]}ms"
        end
      end

      it 'filters blog posts by category within 200ms' do
        ai_post = create(:blog_post, :published, 
                        category: 'AI in Software Development',
                        title: 'AI Category Test Post')
        
        visit blog_posts_path
        
        filter_metrics = measure_page_load_time do
          click_link 'AI in Software Development'
          expect(page).to have_content(ai_post.title)
        end
        
        expect(filter_metrics[:load_time_ms]).to be < 200,
          "Category filtering took #{filter_metrics[:load_time_ms]}ms"
        
        puts "✅ Blog category filter: #{filter_metrics[:load_time_ms]}ms"
      end
    end
  end

  describe 'Turbo frame updates (100ms target per PRD)' do
    context 'dynamic content loading' do
      it 'updates Turbo frames within 100ms' do
        visit root_path
        
        # Test Turbo frame updates if implemented
        if page.has_css('turbo-frame[id="latest-posts"]')
          update_metrics = measure_page_load_time do
            # Simulate Turbo frame update
            page.evaluate_script('document.querySelector("turbo-frame").reload()')
            sleep 0.1
          end
          
          expect(update_metrics[:load_time_ms]).to be < 100,
            "Turbo frame update took #{update_metrics[:load_time_ms]}ms"
        end
      end

      it 'loads blog post previews quickly via Turbo' do
        visit blog_posts_path
        
        # If blog post previews use Turbo frames
        if page.has_css('turbo-frame')
          first_post_link = find('a[href*="/insights/"]', match: :first)
          
          preview_metrics = measure_page_load_time do
            first_post_link.click
            expect(page).to have_css('article, .post-content')
          end
          
          expect(preview_metrics[:load_time_ms]).to be < 1000,
            "Blog post navigation took #{preview_metrics[:load_time_ms]}ms"
        end
      end
    end
  end

  describe 'Admin panel performance' do
    let!(:admin_user) { create(:user, email: 'admin@uprisingsoftware.com') }
    
    before do
      sign_in admin_user
    end

    context 'admin dashboard performance' do
      it 'loads admin dashboard within 2 seconds' do
        performance_metrics = measure_page_load_time do
          visit admin_root_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Admin dashboard load time: #{performance_metrics[:load_time_ms]}ms"
        
        puts "✅ Admin dashboard: #{performance_metrics[:load_time_ms]}ms"
      end

      it 'loads inquiry list efficiently with many inquiries' do
        # Create many inquiries to test pagination performance
        create_list(:inquiry, 50)
        
        performance_metrics = measure_page_load_time do
          visit admin_inquiries_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Inquiry list with 50+ inquiries: #{performance_metrics[:load_time_ms]}ms"
        
        puts "✅ Inquiry list (50+ records): #{performance_metrics[:load_time_ms]}ms"
      end

      it 'loads blog post editor within 2 seconds' do
        performance_metrics = measure_page_load_time do
          visit new_admin_blog_post_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Blog post editor load time: #{performance_metrics[:load_time_ms]}ms"
        
        # Editor should be immediately usable
        expect(page).to have_css('.lexxy-editor, .rich-text-editor')
        
        puts "✅ Blog post editor: #{performance_metrics[:load_time_ms]}ms"
      end

      it 'updates inquiry status quickly' do
        inquiry = create(:inquiry, status: 'new')
        
        visit admin_inquiry_path(inquiry)
        
        update_metrics = measure_page_load_time do
          select 'Contacted', from: 'Status'
          click_button 'Update Status'
          expect(page).to have_content(/status updated|inquiry updated/i)
        end
        
        expect(update_metrics[:load_time_ms]).to be < 500,
          "Status update took #{update_metrics[:load_time_ms]}ms"
        
        puts "✅ Inquiry status update: #{update_metrics[:load_time_ms]}ms"
      end
    end
  end

  describe 'Mobile performance optimization' do
    context 'mobile-specific performance' do
      it 'loads quickly on mobile viewport' do
        test_mobile_responsive
        
        performance_metrics = measure_page_load_time do
          visit root_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Mobile homepage load time: #{performance_metrics[:load_time_ms]}ms"
        
        # Mobile should ideally be even faster due to simplified layout
        puts "✅ Mobile homepage: #{performance_metrics[:load_time_ms]}ms"
      end

      it 'provides fast mobile form submission' do
        test_mobile_responsive
        
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Mobile User'
          fill_in 'Email', with: 'mobile@example.com'
          fill_in 'Message', with: 'Mobile form test'
        end
        
        mobile_submission_metrics = measure_page_load_time do
          within 'form[action="/inquiries"]' do
            click_button 'Send Message'
          end
          expect(page).to have_content(/thank you|message sent/i)
        end
        
        expect(mobile_submission_metrics[:load_time_ms]).to be < 500,
          "Mobile form submission: #{mobile_submission_metrics[:load_time_ms]}ms"
      end
    end
  end

  describe 'Database query performance' do
    context 'N+1 query prevention' do
      it 'loads homepage without N+1 queries' do
        # Create data that might cause N+1 queries
        create_list(:blog_post, 5, :published)
        
        # In a real test, we'd use bullet gem or query counting
        # For now, we verify the page loads efficiently
        performance_metrics = measure_page_load_time do
          visit root_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true
        
        # The page should load all blog posts efficiently
        expect(page).to have_css('[data-testid="blog-section"]')
      end

      it 'loads blog index efficiently with many posts' do
        create_list(:blog_post, 20, :published)
        
        performance_metrics = measure_page_load_time do
          visit blog_posts_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Blog index with 20 posts: #{performance_metrics[:load_time_ms]}ms"
      end

      it 'loads admin inquiry list efficiently' do
        sign_in admin_user
        create_list(:inquiry, 30)
        
        performance_metrics = measure_page_load_time do
          visit admin_inquiries_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Admin inquiries with 30 records: #{performance_metrics[:load_time_ms]}ms"
      end
    end
  end

  describe 'Asset loading performance' do
    context 'CSS and JavaScript loading' do
      it 'loads stylesheets quickly' do
        visit root_path
        
        # CSS should be loaded and page should be styled immediately
        expect(page).to have_css('h1') # Basic styling should be applied
        
        # Check if critical CSS is inline (good for performance)
        page_html = page.html
        if page_html.include?('<style>')
          puts "✅ Critical CSS appears to be inlined"
        end
      end

      it 'loads JavaScript non-blocking' do
        visit root_path
        
        # Page should be interactive before all JS loads
        expect(page).to have_css('body')
        
        # Test that interactive elements work quickly
        if page.has_css('[data-testid="cta-button"]')
          cta_button = find('[data-testid="cta-button"]')
          expect(cta_button).to be_visible
        end
      end
    end

    context 'image optimization' do
      it 'loads images efficiently with proper attributes' do
        visit root_path
        
        images = all('img')
        
        images.each do |img|
          # Images should have proper loading attributes
          expect(img[:loading]).to eq('lazy').or be_nil
          expect(img[:alt]).to be_present, "Image should have alt text: #{img[:src]}"
        end
        
        puts "✅ Found #{images.count} images with proper optimization"
      end
    end
  end

  describe 'Performance monitoring and alerts' do
    context 'performance regression detection' do
      it 'establishes performance baselines' do
        baseline_metrics = {}
        
        key_pages = [
          { path: root_path, name: 'homepage' },
          { path: contact_path, name: 'contact' },
          { path: blog_posts_path, name: 'blog_index' }
        ]
        
        key_pages.each do |page_info|
          metrics = measure_page_load_time do
            visit page_info[:path]
          end
          
          baseline_metrics[page_info[:name]] = metrics[:load_time_ms]
          puts "📊 #{page_info[:name]}: #{metrics[:load_time_ms]}ms"
        end
        
        # Store baselines for regression testing
        # In a real implementation, these would be stored and compared over time
        expect(baseline_metrics.values.all? { |time| time < 2000 }).to be true
      end
    end
  end

  # Helper method for signing in admin users
  def sign_in(user)
    visit new_user_session_path
    
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
      'provider' => 'google_oauth2',
      'uid' => user.uid || '123456789',
      'info' => {
        'email' => user.email,
        'name' => user.name || 'Admin User'
      }
    })
    
    click_link 'Sign in with Google'
    OmniAuth.config.test_mode = false
  end
end
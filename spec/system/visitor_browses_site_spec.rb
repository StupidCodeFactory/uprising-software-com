require 'rails_helper'

RSpec.describe 'Visitor browses the site', type: :system do
  # Test data setup
  let!(:published_blog_post) { create(:blog_post, :published, title: 'AI-Enhanced Development Guide') }
  let!(:draft_blog_post) { create(:blog_post, :draft, title: 'Draft Post') }
  
  describe 'Homepage' do
    context 'when loading the homepage' do
      it 'loads successfully with all key sections' do
        performance_metrics = measure_page_load_time do
          visit root_path
        end

        # Performance verification per PRD requirement
        expect(performance_metrics[:meets_2s_target]).to be_truthy

        # Visual and content verification
        expect(page).to have_css('h1', text: /Uprising Software|Ship Production-Ready Code 3x Faster/)
        expect(page).to have_content('AI-enhanced development')
        expect(page).to have_css('[data-testid="hero-section"]')
        expect(page).to have_css('[data-testid="services-section"]')
        expect(page).to have_css('[data-testid="cta-section"]')
        
        # Capture screenshot for visual design review
        capture_full_page_screenshot('homepage_desktop_initial')
      end

      it 'displays service cards with hover states' do
        visit root_path
        
        # Verify service cards are present
        expect(page).to have_css('[data-testid="service-card"]', minimum: 3)
        
        # Test hover interactions (requires JavaScript)
        service_cards = all('[data-testid="service-card"]')
        expect(service_cards.count).to be >= 3
        
        # Capture service section for design review
        capture_element_screenshot('[data-testid="services-section"]', 'homepage_services_section')
        
        # Verify hover effects work (would need JavaScript execution)
        service_cards.first.hover
        sleep 0.2 # Allow for hover animation
        
        capture_element_screenshot('[data-testid="service-card"]:first-child', 'service_card_hover_state')
      end

      it 'displays blog posts loaded via Turbo' do
        visit root_path
        
        # Should show published blog posts only
        expect(page).to have_content(published_blog_post.title)
        expect(page).not_to have_content(draft_blog_post.title)
        
        # Verify Turbo frame is present for dynamic loading
        expect(page).to have_css('turbo-frame[id="latest-posts"]')
        
        capture_element_screenshot('[data-testid="blog-section"]', 'homepage_blog_section')
      end

      it 'includes conversion tracking elements' do
        visit root_path
        
        # CTA buttons should be present and trackable
        cta_buttons = all('[data-testid="cta-button"], .btn-primary')
        expect(cta_buttons.count).to be >= 2
        
        # Verify tracking attributes
        primary_cta = find('[data-testid="primary-cta"]')
        expect(primary_cta[:href]).to eq(contact_path)
        
        capture_element_screenshot('[data-testid="cta-section"]', 'homepage_cta_section')
      end
    end

    context 'SEO and meta tags' do
      it 'includes all required SEO elements' do
        visit root_path
        
        seo_verification = verify_seo_elements
        
        expect(seo_verification[:title_present]).to be true
        expect(seo_verification[:meta_description]).to be true
        expect(seo_verification[:og_title]).to be true
        expect(seo_verification[:og_description]).to be true
        expect(seo_verification[:og_image]).to be true
        expect(seo_verification[:canonical_url]).to be true
        expect(seo_verification[:structured_data]).to be true
        
        # Verify title content
        expect(page.title).to include('Uprising Software')
        expect(page.title).to include('AI-Enhanced Development')
      end
    end

    context 'accessibility verification' do
      it 'meets basic accessibility standards' do
        visit root_path
        
        accessibility_check = verify_accessibility_basics
        
        expect(accessibility_check[:alt_text_present]).to be true, 
          'All images should have alt text'
        expect(accessibility_check[:headings_hierarchy]).to be true, 
          'Headings should follow proper h1 > h2 > h3 hierarchy'
        
        # Verify ARIA labels on interactive elements
        expect(page).to have_css('[aria-label], [aria-labelledby]', minimum: 1)
      end
    end
  end

  describe 'Services pages' do
    context 'services index page' do
      it 'displays all available services' do
        visit services_path
        
        expect(page).to have_http_status(:ok)
        expect(page).to have_css('h1', text: /Services|Our Solutions/)
        
        # Should display service categories per PRD
        expected_services = [
          'AI-Accelerated Development',
          'Rapid Prototyping', 
          'Technical Architecture',
          'Code Modernization',
          'Technical Advisory',
          'Performance Optimization'
        ]
        
        expected_services.each do |service|
          expect(page).to have_content(service)
        end
        
        capture_full_page_screenshot('services_index_page')
      end
    end

    context 'individual service pages' do
      it 'displays service detail pages with proper content' do
        service_slug = 'ai-accelerated-development'
        visit service_path(service_slug)
        
        expect(page).to have_http_status(:ok)
        expect(page).to have_css('h1')
        expect(page).to have_content('AI-Accelerated Development')
        
        # Should include key messaging per PRD
        expect(page).to have_content(/3x faster|AI-enhanced|machine learning/)
        
        # Should have CTA to contact
        expect(page).to have_link('Get Started', href: contact_path)
        
        capture_full_page_screenshot("service_#{service_slug}_page")
      end
    end
  end

  describe 'Case studies pages' do
    context 'case studies index' do
      it 'displays featured case studies' do
        visit case_studies_path
        
        expect(page).to have_http_status(:ok)
        expect(page).to have_css('h1', text: /Case Studies|Our Work|Success Stories/)
        
        # Should display case studies per PRD
        expected_case_studies = ['Deliveroo', 'BP', 'UK Government']
        expected_case_studies.each do |case_study|
          expect(page).to have_content(case_study)
        end
        
        capture_full_page_screenshot('case_studies_index_page')
      end
    end

    context 'individual case study pages' do
      it 'displays case study details with metrics' do
        case_study_slug = 'deliveroo-scaling'
        visit case_study_path(case_study_slug)
        
        # Page should load successfully with title
        expect(page).to have_css('h1')
        expect(page).to have_content('Scaling Deliveroo\'s Order System')
        
        # Should include specific metrics per PRD requirements
        expect(page).to have_content(/\d+%.*improvement|\d+x.*faster|\d+.*million/)
        
        # Should display metrics section
        expect(page).to have_css('[data-testid="case-study-metrics"]')
        
        # Should display technologies used
        expect(page).to have_css('[data-testid="case-study-technologies"]')
        
        # Screenshot disabled temporarily due to driver compatibility
        # capture_full_page_screenshot("case_study_#{case_study_slug}_page")
      end
    end
  end

  describe 'Blog (Insights) pages' do
    context 'blog index page' do
      it 'displays published blog posts only' do
        visit blog_posts_path
        
        expect(page).to have_http_status(:ok)
        expect(page).to have_css('h1', text: /Insights|Blog|Latest Posts/)
        
        # Should show published posts only
        expect(page).to have_content(published_blog_post.title)
        expect(page).not_to have_content(draft_blog_post.title)
        
        # Should have category filtering
        expect(page).to have_css('[data-testid="category-filter"]')
        
        capture_full_page_screenshot('blog_index_page')
      end

      it 'filters posts by category' do
        ai_post = create(:blog_post, :published, category: 'AI in Software Development', title: 'AI Development Tips')
        technical_post = create(:blog_post, :published, category: 'Technical Deep Dives', title: 'Database Optimization')
        
        visit blog_posts_path
        
        # Test category filtering
        click_link 'AI in Software Development'
        expect(current_path).to eq(category_blog_posts_path('ai-in-software-development'))
        expect(page).to have_content(ai_post.title)
        expect(page).not_to have_content(technical_post.title)
        
        capture_full_page_screenshot('blog_filtered_by_ai_category')
      end
    end

    context 'individual blog post' do
      it 'displays blog post with social sharing and related posts' do
        visit blog_post_path(published_blog_post)
        
        expect(page).to have_http_status(:ok)
        expect(page).to have_css('h1', text: published_blog_post.title)
        expect(page).to have_content(published_blog_post.content)
        
        # Should include social sharing buttons per PRD
        expect(page).to have_css('[data-testid="social-share"]')
        expect(page).to have_css('[data-share-platform="twitter"], [data-share-platform="linkedin"]')
        
        # Should show related posts algorithm
        expect(page).to have_css('[data-testid="related-posts"]')
        
        # Should include SEO elements
        expect(page).to have_css('meta[property="og:title"]', visible: false)
        expect(page).to have_css('meta[property="og:description"]', visible: false)
        
        capture_full_page_screenshot("blog_post_#{published_blog_post.slug}")
      end
    end
  end

  describe 'Newsletter subscription' do
    it 'allows visitors to subscribe to newsletter' do
      visit root_path
      
      # Newsletter signup should be present
      expect(page).to have_css('[data-testid="newsletter-signup"]')
      
      within '[data-testid="newsletter-signup"]' do
        fill_in 'Email', with: 'visitor@example.com'
        click_button 'Subscribe'
      end
      
      # Should show success message
      expect(page).to have_content(/subscribed|thank you|success/i)
      
      # Verify subscription was created
      expect(NewsletterSubscriber.find_by(email: 'visitor@example.com')).to be_present
    end
  end

  describe 'Navigation and user experience' do
    it 'provides smooth navigation between pages' do
      visit root_path
      
      # Test main navigation
      click_link 'Services'
      expect(current_path).to eq(services_path)
      expect(page).to have_css('h1')
      
      click_link 'Case Studies'
      expect(current_path).to eq(case_studies_path)
      expect(page).to have_css('h1')
      
      click_link 'Insights'
      expect(current_path).to eq(blog_posts_path)
      expect(page).to have_css('h1')
      
      click_link 'Contact'
      expect(current_path).to eq(contact_path)
      expect(page).to have_css('h1')
      
      # Test logo/home link
      click_link 'Uprising Software'
      expect(current_path).to eq(root_path)
    end

    it 'displays consistent header and footer across pages' do
      pages_to_test = [root_path, services_path, case_studies_path, blog_posts_path, contact_path]
      
      pages_to_test.each do |page_path|
        visit page_path
        
        # Header should be consistent
        expect(page).to have_css('header, nav')
        expect(page).to have_link('Uprising Software')
        expect(page).to have_link('Services')
        expect(page).to have_link('Contact')
        
        # Footer should be consistent
        expect(page).to have_css('footer')
        expect(page).to have_content('Uprising Software')
      end
    end
  end

  describe 'Error handling' do
    it 'displays 404 page for non-existent routes' do
      visit '/non-existent-page'
      
      expect(page).to have_http_status(404)
      expect(page).to have_content(/not found|404/i)
      
      # Should still have navigation to get back to site
      expect(page).to have_link('Home')
    end
  end

  # Helper methods for test data creation
  def create_test_blog_posts
    create(:blog_post, :published, 
           title: 'AI Pair Programming Best Practices',
           category: 'AI in Software Development',
           excerpt: 'Learn how to effectively collaborate with AI coding assistants')
    
    create(:blog_post, :published,
           title: 'Scaling Rails Applications to Millions of Users', 
           category: 'Technical Deep Dives',
           excerpt: 'Performance optimization strategies for high-traffic applications')
           
    create(:blog_post, :published,
           title: 'Building Enterprise Software with Modern Practices',
           category: 'Industry Best Practices', 
           excerpt: 'How we approach large-scale software development')
  end
end
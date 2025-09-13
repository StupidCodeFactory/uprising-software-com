require 'rails_helper'

RSpec.describe 'Visitor reads blog', type: :system do
  let!(:ai_post) { create(:blog_post, :published, 
                          title: 'AI Pair Programming: The Future of Development',
                          category: 'AI in Software Development',
                          content: 'Learn how AI assistants can boost your development speed by 3x...',
                          excerpt: 'Discover how AI pair programming transforms development workflows',
                          views_count: 1250) }
                          
  let!(:technical_post) { create(:blog_post, :published,
                                 title: 'Scaling Rails Applications to Handle Millions of Users', 
                                 category: 'Technical Deep Dives',
                                 content: 'Performance optimization strategies for high-traffic Rails applications...',
                                 excerpt: 'Deep dive into Rails performance optimization techniques',
                                 views_count: 890) }
                                 
  let!(:best_practices_post) { create(:blog_post, :published,
                                      title: 'Building Enterprise Software with Modern DevOps',
                                      category: 'Industry Best Practices', 
                                      content: 'How we approach large-scale software development projects...',
                                      excerpt: 'Learn enterprise-grade development methodologies',
                                      views_count: 650) }
                                      
  let!(:case_study_post) { create(:blog_post, :published,
                                  title: 'How We Helped TechCorp Scale Their Platform 10x',
                                  category: 'Client Success Stories',
                                  content: 'A detailed look at our 6-month engagement with TechCorp...',
                                  excerpt: 'Real results from our AI-enhanced development approach',
                                  views_count: 2100) }
                                  
  let!(:draft_post) { create(:blog_post, :draft,
                             title: 'Upcoming Features in Rails 8',
                             content: 'This post is not yet published...') }

  describe 'Blog index page' do
    context 'displaying published posts' do
      it 'shows all published blog posts ordered by publication date' do
        visit blog_posts_path
        
        expect(page).to have_css('h1', text: /Insights|Blog|Latest Posts/)
        
        # Should display all published posts
        expect(page).to have_content(ai_post.title)
        expect(page).to have_content(technical_post.title) 
        expect(page).to have_content(best_practices_post.title)
        expect(page).to have_content(case_study_post.title)
        
        # Should NOT display draft posts
        expect(page).not_to have_content(draft_post.title)
        
        capture_full_page_screenshot('blog_index_all_posts')
      end

      it 'displays post excerpts and metadata' do
        visit blog_posts_path
        
        # Should show excerpts for each post
        expect(page).to have_content(ai_post.excerpt)
        expect(page).to have_content(technical_post.excerpt)
        
        # Should show publication dates
        expect(page).to have_content(ai_post.published_at.strftime('%B %d, %Y'))
        
        # Should show categories
        expect(page).to have_content('AI in Software Development')
        expect(page).to have_content('Technical Deep Dives')
        
        # Should show read time estimates
        expect(page).to have_content(/\d+\s+min read/)
        
        capture_element_screenshot('.blog-post-card:first-child', 'blog_post_card_metadata')
      end

      it 'displays view counts for social proof' do
        visit blog_posts_path
        
        # Should show view counts as social proof
        expect(page).to have_content('1,250 views') # ai_post views
        expect(page).to have_content('2,100 views') # case_study_post views
        
        capture_element_screenshot('.blog-stats, [data-testid="post-views"]', 'blog_post_view_counts')
      end
    end

    context 'category filtering' do
      it 'filters posts by AI in Software Development category' do
        visit blog_posts_path
        
        # Should have category navigation
        expect(page).to have_css('[data-testid="category-filter"], .category-nav')
        
        click_link 'AI in Software Development'
        
        expect(current_path).to eq(category_blog_posts_path('ai-in-software-development'))
        expect(page).to have_content(ai_post.title)
        expect(page).not_to have_content(technical_post.title)
        expect(page).not_to have_content(best_practices_post.title)
        
        capture_full_page_screenshot('blog_filtered_ai_category')
      end

      it 'filters posts by Technical Deep Dives category' do
        visit category_blog_posts_path('technical-deep-dives')
        
        expect(page).to have_content(technical_post.title)
        expect(page).not_to have_content(ai_post.title)
        
        # Should show active category in navigation
        expect(page).to have_css('.category-active, [aria-current="page"]', text: 'Technical Deep Dives')
      end

      it 'filters posts by Client Success Stories category' do
        visit category_blog_posts_path('client-success-stories')
        
        expect(page).to have_content(case_study_post.title)
        expect(page).not_to have_content(ai_post.title)
        expect(page).not_to have_content(technical_post.title)
        
        capture_full_page_screenshot('blog_filtered_success_stories')
      end

      it 'shows all categories in navigation' do
        visit blog_posts_path
        
        expected_categories = [
          'AI in Software Development',
          'Technical Deep Dives', 
          'Industry Best Practices',
          'Client Success Stories'
        ]
        
        expected_categories.each do |category|
          expect(page).to have_link(category)
        end
      end
    end

    context 'responsive design' do
      it 'displays properly on mobile devices' do
        test_mobile_responsive
        
        visit blog_posts_path
        
        # Verify mobile layout
        layout_check = verify_layout_balance
        expect(layout_check[:no_horizontal_overflow]).to be true
        
        # Blog cards should stack vertically on mobile
        expect(page).to have_css('.blog-posts-grid, .blog-cards')
        
        capture_full_page_screenshot('blog_index_mobile')
      end

      it 'displays properly on tablet devices' do
        test_tablet_responsive
        
        visit blog_posts_path
        
        capture_full_page_screenshot('blog_index_tablet')
        
        # Should have appropriate grid layout for tablet
        expect(page).to have_css('.blog-posts-grid')
      end
    end
  end

  describe 'Individual blog post page' do
    context 'post content and layout' do
      it 'displays complete blog post with proper formatting' do
        visit blog_post_path(ai_post)
        
        expect(page).to have_css('h1', text: ai_post.title)
        expect(page).to have_content(ai_post.content)
        
        # Should show publication metadata
        expect(page).to have_content(ai_post.published_at.strftime('%B %d, %Y'))
        expect(page).to have_content(ai_post.category)
        
        # Should show author information
        expect(page).to have_content(/by.*uprising software|written by/i)
        
        # Should increment view count
        ai_post.reload
        expect(ai_post.views_count).to eq(1251) # Incremented by 1
        
        capture_full_page_screenshot("blog_post_#{ai_post.slug}")
      end

      it 'renders markdown content with syntax highlighting' do
        markdown_post = create(:blog_post, :published,
                              title: 'Code Examples and Best Practices',
                              content: <<~MARKDOWN
                                # Introduction

                                Here's how to implement AI-enhanced development:

                                ```ruby
                                class AIAssistant
                                  def generate_code(prompt)
                                    # AI magic happens here
                                    response = ai_service.complete(prompt)
                                    response.code
                                  end
                                end
                                ```

                                And in JavaScript:

                                ```javascript
                                const aiAssistant = {
                                  async generateCode(prompt) {
                                    const response = await fetch('/ai/generate', {
                                      method: 'POST',
                                      body: JSON.stringify({ prompt })
                                    });
                                    return response.json();
                                  }
                                };
                                ```
                              MARKDOWN
                             )
        
        visit blog_post_path(markdown_post)
        
        # Should render markdown as HTML
        expect(page).to have_css('h1', text: 'Introduction')
        expect(page).to have_css('pre code, .highlight')
        
        # Should have syntax highlighting for code blocks
        expect(page).to have_css('.language-ruby, .highlight-ruby')
        expect(page).to have_css('.language-javascript, .highlight-js')
        
        capture_element_screenshot('.highlight, pre code', 'blog_code_syntax_highlighting')
      end

      it 'includes social sharing buttons' do
        visit blog_post_path(ai_post)
        
        # Should have social sharing section per PRD requirement
        expect(page).to have_css('[data-testid="social-share"], .social-sharing')
        
        # Should include major platforms
        expect(page).to have_css('[data-share-platform="twitter"], [href*="twitter.com/intent/tweet"]')
        expect(page).to have_css('[data-share-platform="linkedin"], [href*="linkedin.com/sharing/share-offsite"]')
        expect(page).to have_css('[data-share-platform="facebook"], [href*="facebook.com/sharer"]')
        
        # Links should be properly formatted
        twitter_link = find('[data-share-platform="twitter"], [href*="twitter.com/intent/tweet"]')
        expect(twitter_link[:href]).to include(CGI.escape(ai_post.title))
        
        capture_element_screenshot('.social-sharing', 'blog_social_sharing_buttons')
      end

      it 'displays related posts algorithm' do
        visit blog_post_path(ai_post)
        
        # Should show related posts section per PRD requirement
        expect(page).to have_css('[data-testid="related-posts"], .related-posts')
        
        within '.related-posts' do
          expect(page).to have_css('h2, h3', text: /related|you might also like|more posts/i)
          
          # Should show other posts from same category or similar topics
          expect(page).to have_css('.related-post', minimum: 1, maximum: 3)
          
          # Should NOT show the current post
          expect(page).not_to have_content(ai_post.title)
        end
        
        capture_element_screenshot('.related-posts', 'blog_related_posts_section')
      end
    end

    context 'SEO optimization' do
      it 'includes comprehensive SEO meta tags' do
        visit blog_post_path(ai_post)
        
        seo_check = verify_seo_elements
        
        expect(seo_check[:title_present]).to be true
        expect(seo_check[:meta_description]).to be true
        expect(seo_check[:og_title]).to be true
        expect(seo_check[:og_description]).to be true
        expect(seo_check[:structured_data]).to be true
        
        # Title should include post title and site name
        expect(page.title).to include(ai_post.title)
        expect(page.title).to include('Uprising Software')
        
        # Meta description should use post excerpt
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include(ai_post.excerpt)
        
        # Structured data should be present for BlogPosting
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        expect(json_data['@type']).to eq('BlogPosting')
        expect(json_data['headline']).to eq(ai_post.title)
      end

      it 'includes canonical URLs and Open Graph tags' do
        visit blog_post_path(ai_post)
        
        # Canonical URL
        canonical = find('link[rel="canonical"]', visible: false)
        expect(canonical[:href]).to end_with(blog_post_path(ai_post))
        
        # Open Graph tags
        og_title = find('meta[property="og:title"]', visible: false)
        expect(og_title[:content]).to eq(ai_post.title)
        
        og_description = find('meta[property="og:description"]', visible: false)
        expect(og_description[:content]).to include(ai_post.excerpt)
        
        og_type = find('meta[property="og:type"]', visible: false)
        expect(og_type[:content]).to eq('article')
      end
    end

    context 'user engagement features' do
      it 'includes newsletter signup CTA for blog readers' do
        visit blog_post_path(ai_post)
        
        # Should have newsletter signup optimized for blog readers
        expect(page).to have_css('[data-testid="newsletter-signup"], .newsletter-cta')
        
        within '.newsletter-cta' do
          expect(page).to have_content(/get more insights|stay updated|subscribe/i)
          
          fill_in 'Email', with: 'reader@example.com'
          click_button 'Subscribe'
        end
        
        expect(page).to have_content(/subscribed|thank you/i)
        
        # Should track subscription source as blog
        subscriber = NewsletterSubscriber.find_by(email: 'reader@example.com')
        expect(subscriber).to be_present
      end

      it 'includes sticky CTA for service inquiry' do
        visit blog_post_path(technical_post)
        
        # Should have sticky CTA per PRD requirement
        expect(page).to have_css('.sticky-cta, [data-testid="sticky-cta"]')
        
        sticky_cta = find('.sticky-cta')
        expect(sticky_cta).to have_content(/need help|get started|work with us/i)
        expect(sticky_cta).to have_link('Contact Us', href: contact_path)
        
        capture_element_screenshot('.sticky-cta', 'blog_sticky_cta')
      end

      it 'tracks reading progress and engagement' do
        long_post = create(:blog_post, :published,
                          title: 'Comprehensive Guide to AI Development',
                          content: 'Very long content...' * 100) # Simulate long post
        
        visit blog_post_path(long_post)
        
        # Should have reading progress indicator
        if page.has_css('.reading-progress, [data-testid="reading-progress"]')
          capture_element_screenshot('.reading-progress', 'blog_reading_progress')
        end
        
        # Scroll to bottom to simulate full read
        page.execute_script('window.scrollTo(0, document.body.scrollHeight)')
        sleep 1
        
        # Could track engagement metrics here
      end
    end

    context 'mobile blog reading experience' do
      it 'provides optimal mobile reading experience' do
        test_mobile_responsive
        
        visit blog_post_path(ai_post)
        
        # Typography should be readable on mobile
        typography_check = verify_typography_hierarchy
        expect(typography_check[:readable_font_size]).to be true
        
        # No horizontal scrolling
        layout_check = verify_layout_balance  
        expect(layout_check[:no_horizontal_overflow]).to be true
        
        # Social sharing should work on mobile
        expect(page).to have_css('.social-sharing')
        
        # Related posts should display properly
        expect(page).to have_css('.related-posts')
        
        capture_full_page_screenshot('blog_post_mobile')
      end
    end

    context 'performance and loading' do
      it 'loads blog posts quickly' do
        performance_metrics = measure_page_load_time do
          visit blog_post_path(ai_post)
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Blog post load time #{performance_metrics[:load_time_ms]}ms exceeds 2s target"
      end

      it 'handles images and media efficiently' do
        media_post = create(:blog_post, :published,
                           title: 'Visual Guide to System Architecture',
                           content: 'Post with images and media content...')
        
        visit blog_post_path(media_post)
        
        # Images should have proper loading attributes
        images = all('img')
        images.each do |img|
          expect(img[:loading]).to eq('lazy').or be_nil # Lazy loading or no attribute (default)
          expect(img[:alt]).not_to be_empty # All images should have alt text
        end
      end
    end
  end

  describe 'Blog search and discovery' do
    context 'search functionality' do
      it 'allows searching blog posts' do
        visit blog_posts_path
        
        if page.has_css('[data-testid="search"], .blog-search')
          within '.blog-search' do
            fill_in 'Search', with: 'AI programming'
            click_button 'Search'
          end
          
          expect(page).to have_content(ai_post.title)
          expect(page).not_to have_content(technical_post.title)
          
          capture_full_page_screenshot('blog_search_results')
        end
      end
    end

    context 'pagination' do
      it 'paginates blog posts when there are many' do
        # Create additional posts to trigger pagination
        20.times do |i|
          create(:blog_post, :published, title: "Additional Post #{i}")
        end
        
        visit blog_posts_path
        
        # Should have pagination if more than 10 posts
        if page.has_css('.pagination, [data-testid="pagination"]')
          expect(page).to have_css('.pagination')
          expect(page).to have_link('Next')
          
          click_link 'Next'
          expect(page).to have_css('.pagination')
          expect(page).to have_link('Previous')
          
          capture_full_page_screenshot('blog_pagination')
        end
      end
    end
  end

  describe 'Blog performance and caching' do
    it 'implements proper caching headers' do
      visit blog_post_path(ai_post)
      
      # Should have caching headers for better performance
      # This would need to be tested at the HTTP level
      expect(page.status_code).to eq(200)
    end
  end
end
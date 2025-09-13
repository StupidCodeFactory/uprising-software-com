require 'rails_helper'

RSpec.describe 'SEO verification', type: :system do
  let!(:published_blog_post) { create(:blog_post, :published,
                                      title: 'AI-Enhanced Development: The Future of Software',
                                      excerpt: 'Discover how AI is revolutionizing software development practices',
                                      category: 'AI in Software Development',
                                      slug: 'ai-enhanced-development-future-software') }

  describe 'Homepage SEO optimization' do
    context 'meta tags and title optimization' do
      it 'includes comprehensive homepage meta tags' do
        visit root_path
        
        seo_check = verify_seo_elements
        
        # Title tag should be optimized
        expect(seo_check[:title_present]).to be true
        expect(page.title).to include('Uprising Software')
        expect(page.title).to include('AI-Enhanced Development')
        expect(page.title.length).to be_between(30, 60), 'Title should be 30-60 characters for SEO'
        
        # Meta description should be present and optimized
        expect(seo_check[:meta_description]).to be true
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include('AI-enhanced development')
        expect(meta_desc[:content]).to include('3x faster')
        expect(meta_desc[:content].length).to be_between(120, 160), 'Meta description should be 120-160 characters'
        
        # Meta keywords should target PRD keywords
        expect(seo_check[:meta_keywords]).to be true
        meta_keywords = find('meta[name="keywords"]', visible: false)
        expected_keywords = [
          'AI software development',
          'Rails consulting services', 
          'Technical co-founder as a service',
          'MVP development agency'
        ]
        expected_keywords.each do |keyword|
          expect(meta_keywords[:content]).to include(keyword)
        end
        
        capture_full_page_screenshot('homepage_seo_verification')
      end

      it 'includes Open Graph meta tags for social sharing' do
        visit root_path
        
        seo_check = verify_seo_elements
        
        expect(seo_check[:og_title]).to be true
        og_title = find('meta[property="og:title"]', visible: false)
        expect(og_title[:content]).to include('Uprising Software')
        
        expect(seo_check[:og_description]).to be true
        og_description = find('meta[property="og:description"]', visible: false)
        expect(og_description[:content]).to include('AI-enhanced development')
        
        expect(seo_check[:og_image]).to be true
        og_image = find('meta[property="og:image"]', visible: false)
        expect(og_image[:content]).to match(/https?:\/\/.*\.(jpg|png|webp)/)
        
        # Additional Open Graph tags
        og_type = find('meta[property="og:type"]', visible: false)
        expect(og_type[:content]).to eq('website')
        
        og_url = find('meta[property="og:url"]', visible: false)
        expect(og_url[:content]).to include(root_url.chomp('/'))
        
        # Twitter Card tags
        twitter_card = find('meta[name="twitter:card"]', visible: false)
        expect(twitter_card[:content]).to eq('summary_large_image')
        
        capture_element_screenshot('head', 'homepage_open_graph_tags', visible: false)
      end

      it 'includes canonical URL to prevent duplicate content' do
        visit root_path
        
        seo_check = verify_seo_elements
        expect(seo_check[:canonical_url]).to be true
        
        canonical = find('link[rel="canonical"]', visible: false)
        expect(canonical[:href]).to eq(root_url.chomp('/'))
      end

      it 'includes structured data for organization' do
        visit root_path
        
        seo_check = verify_seo_elements
        expect(seo_check[:structured_data]).to be true
        
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        
        expect(json_data['@context']).to eq('https://schema.org')
        expect(json_data['@type']).to eq('Organization')
        expect(json_data['name']).to eq('Uprising Software')
        expect(json_data['description']).to include('AI-enhanced development')
        expect(json_data['url']).to eq(root_url.chomp('/'))
        
        # Should include services offered
        expect(json_data['hasOfferCatalog']).to be_present
        services = json_data['hasOfferCatalog']['itemListElement']
        expect(services).to be_an(Array)
        
        service_names = services.map { |s| s['name'] }
        expect(service_names).to include('AI-Accelerated Development')
        expect(service_names).to include('MVP Development')
      end
    end

    context 'technical SEO implementation' do
      it 'includes proper viewport meta tag for mobile SEO' do
        visit root_path
        
        viewport = find('meta[name="viewport"]', visible: false)
        expect(viewport[:content]).to include('width=device-width')
        expect(viewport[:content]).to include('initial-scale=1')
      end

      it 'includes charset declaration' do
        visit root_path
        
        charset = find('meta[charset], meta[http-equiv="Content-Type"]', visible: false)
        expect(charset[:charset]).to eq('utf-8').or be_nil
        expect(charset[:content]).to include('utf-8').or be_nil
      end

      it 'includes robots meta tag' do
        visit root_path
        
        robots = find('meta[name="robots"]', visible: false)
        expect(robots[:content]).to include('index')
        expect(robots[:content]).to include('follow')
      end
    end
  end

  describe 'Service pages SEO optimization' do
    context 'individual service page SEO' do
      it 'optimizes AI-accelerated development service page' do
        visit service_path('ai-accelerated-development')
        
        # Title should be service-specific
        expect(page.title).to include('AI-Accelerated Development')
        expect(page.title).to include('Uprising Software')
        
        # Meta description should be service-focused
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include('AI-accelerated development')
        expect(meta_desc[:content]).to include('3x faster')
        
        # H1 should match title intent
        expect(page).to have_css('h1', text: /AI-Accelerated Development/)
        
        # Should include service-specific keywords
        expect(page.html).to include('machine learning')
        expect(page.html).to include('artificial intelligence')
        expect(page.html).to include('development acceleration')
        
        capture_full_page_screenshot('service_ai_development_seo')
      end

      it 'includes structured data for service pages' do
        visit service_path('ai-accelerated-development')
        
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        
        expect(json_data['@type']).to eq('Service')
        expect(json_data['name']).to include('AI-Accelerated Development')
        expect(json_data['provider']['name']).to eq('Uprising Software')
        expect(json_data['description']).to include('AI')
      end

      it 'optimizes all service pages for target keywords' do
        service_pages = [
          { slug: 'ai-accelerated-development', keywords: ['AI development', 'machine learning', 'artificial intelligence'] },
          { slug: 'rapid-prototyping', keywords: ['MVP development', 'rapid prototyping', 'startup development'] },
          { slug: 'technical-architecture', keywords: ['system architecture', 'technical planning', 'scalable systems'] },
          { slug: 'code-modernization', keywords: ['legacy code', 'modernization', 'refactoring'] },
          { slug: 'technical-advisory', keywords: ['CTO services', 'technical consultant', 'technical advisor'] },
          { slug: 'performance-optimization', keywords: ['performance optimization', 'scalability', 'system performance'] }
        ]
        
        service_pages.each do |service|
          visit service_path(service[:slug])
          
          # Each service should have optimized meta tags
          expect(page.title).to be_present
          meta_desc = find('meta[name="description"]', visible: false)
          expect(meta_desc[:content]).to be_present
          
          # Should include target keywords in content
          service[:keywords].each do |keyword|
            expect(page.html.downcase).to include(keyword.downcase)
          end
        end
      end
    end
  end

  describe 'Case study SEO optimization' do
    context 'case study page SEO' do
      it 'optimizes Deliveroo case study page' do
        visit case_study_path('deliveroo-scaling')
        
        expect(page.title).to include('Deliveroo')
        expect(page.title).to include('Case Study')
        
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include('Deliveroo')
        expect(meta_desc[:content]).to include('scaling')
        
        # Should include metrics for social proof
        expect(page.html).to match(/\d+%.*improvement|\d+x.*faster|\d+.*million/)
        
        capture_full_page_screenshot('case_study_deliveroo_seo')
      end

      it 'includes case study structured data' do
        visit case_study_path('deliveroo-scaling')
        
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        
        expect(json_data['@type']).to eq('Article')
        expect(json_data['headline']).to include('Deliveroo')
        expect(json_data['author']['name']).to eq('Uprising Software')
      end
    end
  end

  describe 'Blog post SEO optimization' do
    context 'individual blog post SEO' do
      it 'includes comprehensive blog post meta tags' do
        visit blog_post_path(published_blog_post)
        
        # Title should include post title and site name
        expect(page.title).to include(published_blog_post.title)
        expect(page.title).to include('Uprising Software')
        expect(page.title.length).to be <= 60
        
        # Meta description should use post excerpt
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include(published_blog_post.excerpt)
        expect(meta_desc[:content].length).to be_between(120, 160)
        
        # Should include article-specific Open Graph tags
        og_type = find('meta[property="og:type"]', visible: false)
        expect(og_type[:content]).to eq('article')
        
        og_title = find('meta[property="og:title"]', visible: false)
        expect(og_title[:content]).to eq(published_blog_post.title)
        
        # Article-specific meta tags
        published_time = find('meta[property="article:published_time"]', visible: false)
        expect(published_time[:content]).to include(published_blog_post.published_at.iso8601)
        
        article_author = find('meta[property="article:author"]', visible: false)
        expect(article_author[:content]).to include('Uprising Software')
        
        capture_full_page_screenshot("blog_post_#{published_blog_post.slug}_seo")
      end

      it 'includes blog post structured data' do
        visit blog_post_path(published_blog_post)
        
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        
        expect(json_data['@type']).to eq('BlogPosting')
        expect(json_data['headline']).to eq(published_blog_post.title)
        expect(json_data['description']).to include(published_blog_post.excerpt)
        expect(json_data['author']['name']).to eq('Uprising Software')
        expect(json_data['publisher']['name']).to eq('Uprising Software')
        expect(json_data['datePublished']).to include(published_blog_post.published_at.iso8601)
        expect(json_data['dateModified']).to include(published_blog_post.updated_at.iso8601)
        
        # Should include main entity/topic
        expect(json_data['about']).to be_present
        expect(json_data['keywords']).to include('AI')
        expect(json_data['keywords']).to include('software development')
      end

      it 'optimizes blog post URLs for SEO' do
        visit blog_post_path(published_blog_post)
        
        # URL should be SEO-friendly
        expect(current_path).to eq("/insights/#{published_blog_post.slug}")
        expect(published_blog_post.slug).to match(/^[a-z0-9-]+$/) # Should be lowercase with hyphens
        expect(published_blog_post.slug.length).to be <= 60
        
        # Canonical URL should match current URL
        canonical = find('link[rel="canonical"]', visible: false)
        expect(canonical[:href]).to end_with(blog_post_path(published_blog_post))
      end
    end

    context 'blog index SEO' do
      it 'optimizes blog index page' do
        visit blog_posts_path
        
        expect(page.title).to include('Insights')
        expect(page.title).to include('Uprising Software')
        
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include('insights')
        expect(meta_desc[:content]).to include('AI development')
        expect(meta_desc[:content]).to include('software development')
        
        # Should include structured data for blog
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        expect(json_data['@type']).to eq('Blog')
      end

      it 'optimizes category pages' do
        visit category_blog_posts_path('ai-in-software-development')
        
        expect(page.title).to include('AI in Software Development')
        expect(page.title).to include('Insights')
        
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include('AI in software development')
        
        capture_full_page_screenshot('blog_category_ai_development_seo')
      end
    end
  end

  describe 'Contact page SEO optimization' do
    context 'contact page meta tags' do
      it 'optimizes contact page for local SEO' do
        visit contact_path
        
        expect(page.title).to include('Contact')
        expect(page.title).to include('Uprising Software')
        
        meta_desc = find('meta[name="description"]', visible: false)
        expect(meta_desc[:content]).to include('contact')
        expect(meta_desc[:content]).to include('AI development')
        expect(meta_desc[:content]).to include('consultation')
        
        # Should include structured data for contact
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        expect(json_data['@type']).to eq('ContactPage')
        expect(json_data['name']).to eq('Contact Uprising Software')
      end
    end
  end

  describe 'Technical SEO verification' do
    context 'site-wide technical SEO' do
      it 'includes proper HTML lang attribute' do
        visit root_path
        
        html_element = find('html', visible: false)
        expect(html_element[:lang]).to eq('en')
      end

      it 'includes XML sitemap reference' do
        visit root_path
        
        # Should reference sitemap in robots.txt (tested elsewhere)
        # Here we verify sitemap link if present in HTML
        if page.has_css('link[type="application/xml"]', visible: false)
          sitemap_link = find('link[type="application/xml"]', visible: false)
          expect(sitemap_link[:href]).to include('sitemap')
        end
      end

      it 'implements proper heading hierarchy' do
        pages_to_test = [
          root_path,
          services_path,
          case_studies_path,
          blog_posts_path,
          contact_path
        ]
        
        pages_to_test.each do |page_path|
          visit page_path
          
          accessibility_check = verify_accessibility_basics
          expect(accessibility_check[:headings_hierarchy]).to be true,
            "Page #{page_path} should have proper heading hierarchy (h1 > h2 > h3)"
        end
      end

      it 'includes proper internal linking structure' do
        visit root_path
        
        # Should link to all main sections
        expect(page).to have_link(href: services_path)
        expect(page).to have_link(href: case_studies_path)
        expect(page).to have_link(href: blog_posts_path)
        expect(page).to have_link(href: contact_path)
        
        # Links should have descriptive anchor text
        service_link = find("a[href='#{services_path}']")
        expect(service_link.text).to include('Services')
        expect(service_link.text).not_to eq('Click here')
        expect(service_link.text).not_to eq('Read more')
      end
    end

    context 'page speed and Core Web Vitals optimization' do
      it 'loads pages quickly for SEO ranking factors' do
        pages = [root_path, services_path, blog_posts_path, contact_path]
        
        pages.each do |page_path|
          performance_metrics = measure_page_load_time do
            visit page_path
          end
          
          expect(performance_metrics[:meets_2s_target]).to be true,
            "Page #{page_path} load time #{performance_metrics[:load_time_ms]}ms exceeds 2s (SEO ranking factor)"
          
          # Preferably under 1s for best SEO results
          if performance_metrics[:meets_1s_target]
            puts "✅ Page #{page_path} loads in under 1s (#{performance_metrics[:load_time_ms]}ms)"
          end
        end
      end

      it 'minimizes Cumulative Layout Shift for Core Web Vitals' do
        visit root_path
        
        cls_metrics = verify_no_layout_shift
        expect(cls_metrics[:good_cls]).to be true,
          "CLS score #{cls_metrics[:cls_score]} should be < 0.1 for good Core Web Vitals"
      end
    end

    context 'mobile SEO optimization' do
      it 'passes mobile-friendly test requirements' do
        test_mobile_responsive
        
        visit root_path
        
        # Content should be readable without zooming
        typography_check = verify_typography_hierarchy
        expect(typography_check[:readable_font_size]).to be true
        
        # Touch targets should be adequately sized
        touch_targets = verify_touch_targets_mobile
        expect(touch_targets[:adequate_touch_targets]).to be true
        
        # No horizontal scrolling
        layout_check = verify_layout_balance
        expect(layout_check[:no_horizontal_overflow]).to be true
        
        capture_full_page_screenshot('mobile_seo_friendly')
      end
    end
  end

  describe 'Local SEO optimization' do
    context 'business information structured data' do
      it 'includes local business information' do
        visit root_path
        
        structured_data = find('script[type="application/ld+json"]', visible: false)
        json_data = JSON.parse(structured_data.text)
        
        # Should include business address if applicable
        if json_data['address']
          expect(json_data['address']['@type']).to eq('PostalAddress')
          expect(json_data['address']['addressCountry']).to be_present
        end
        
        # Should include contact information
        expect(json_data['contactPoint']).to be_present
        expect(json_data['contactPoint']['contactType']).to eq('customer service')
        expect(json_data['contactPoint']['email']).to include('@uprisingsoftware.com')
      end
    end
  end

  describe 'Social media SEO optimization' do
    context 'social sharing optimization' do
      it 'includes Twitter Card meta tags' do
        visit blog_post_path(published_blog_post)
        
        twitter_card = find('meta[name="twitter:card"]', visible: false)
        expect(twitter_card[:content]).to eq('summary_large_image')
        
        twitter_title = find('meta[name="twitter:title"]', visible: false)
        expect(twitter_title[:content]).to eq(published_blog_post.title)
        
        twitter_description = find('meta[name="twitter:description"]', visible: false)
        expect(twitter_description[:content]).to include(published_blog_post.excerpt)
        
        if page.has_css('meta[name="twitter:site"]', visible: false)
          twitter_site = find('meta[name="twitter:site"]', visible: false)
          expect(twitter_site[:content]).to start_with('@')
        end
      end

      it 'includes LinkedIn-optimized Open Graph tags' do
        visit root_path
        
        og_image = find('meta[property="og:image"]', visible: false)
        expect(og_image[:content]).to be_present
        
        # LinkedIn prefers 1200x627 images
        og_image_width = find('meta[property="og:image:width"]', visible: false)
        og_image_height = find('meta[property="og:image:height"]', visible: false)
        
        if og_image_width && og_image_height
          expect(og_image_width[:content].to_i).to be >= 1200
          expect(og_image_height[:content].to_i).to be >= 600
        end
      end
    end
  end

  describe 'SEO monitoring and validation' do
    context 'ongoing SEO health checks' do
      it 'validates meta tag lengths for optimal display' do
        pages_to_check = [
          root_path,
          service_path('ai-accelerated-development'),
          blog_post_path(published_blog_post),
          contact_path
        ]
        
        pages_to_check.each do |page_path|
          visit page_path
          
          # Title length check
          title_length = page.title.length
          expect(title_length).to be_between(30, 60),
            "Page #{page_path} title length #{title_length} should be 30-60 characters"
          
          # Meta description length check
          meta_desc = find('meta[name="description"]', visible: false)
          desc_length = meta_desc[:content].length
          expect(desc_length).to be_between(120, 160),
            "Page #{page_path} meta description length #{desc_length} should be 120-160 characters"
        end
      end

      it 'ensures no duplicate title tags across pages' do
        page_titles = []
        
        pages = [root_path, services_path, blog_posts_path, contact_path]
        pages.each do |page_path|
          visit page_path
          page_titles << page.title
        end
        
        expect(page_titles.uniq.length).to eq(page_titles.length),
          'All pages should have unique title tags'
      end

      it 'validates structured data syntax' do
        visit root_path
        
        structured_data_scripts = all('script[type="application/ld+json"]', visible: false)
        
        structured_data_scripts.each do |script|
          expect { JSON.parse(script.text) }.not_to raise_error,
            'All structured data should be valid JSON'
        end
      end
    end
  end
end
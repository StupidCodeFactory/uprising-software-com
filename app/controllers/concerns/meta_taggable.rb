module MetaTaggable
  extend ActiveSupport::Concern

  private

  def set_meta_tags_for_page(title: nil, description: nil, keywords: [], image: nil, canonical_url: nil, robots: 'index, follow')
    full_title = build_full_title(title)
    canonical = canonical_url || request.original_url
    
    # Set instance variables for layout
    @page_title = full_title
    @meta_description = description || default_page_description
    @meta_keywords = keywords.join(', ')
    @canonical_url = canonical
    @robots = robots
    @og_title = title || 'Uprising Software - AI-Enhanced Software Development'
    @og_description = description || default_page_description
    @og_image = image || default_og_image
    @twitter_title = title || 'Uprising Software - AI-Enhanced Software Development'
    @twitter_description = description || default_page_description
    @twitter_image = image || default_og_image
  end

  def set_meta_tags_for_blog_post(blog_post)
    full_title = build_full_title(blog_post.seo_title || blog_post.title)
    description = blog_post.seo_description || blog_post.excerpt
    keywords = blog_post.seo_keywords&.join(', ') || generate_blog_keywords(blog_post)
    canonical = blog_post_url(blog_post)
    
    # Set instance variables for layout
    @page_title = full_title
    @meta_description = description
    @meta_keywords = keywords
    @canonical_url = canonical
    @robots = blog_post.published? ? 'index, follow' : 'noindex, nofollow'
    @og_type = 'article'
    @og_title = blog_post.title
    @og_description = description
    @og_image = blog_post.featured_image_url || default_og_image
    @twitter_title = blog_post.title
    @twitter_description = description
    @twitter_image = blog_post.featured_image_url || default_og_image
    @article_published_time = blog_post.published_at&.iso8601
    @article_modified_time = blog_post.updated_at&.iso8601
    @article_section = blog_post.category_label
    @article_author = 'Uprising Software'
  end

  def set_meta_tags_for_service(service)
    title = "#{service[:title]} | Professional Services"
    description = service[:description] || "Expert #{service[:title].downcase} services from Uprising Software. #{default_service_description}"
    keywords = generate_service_keywords(service)
    canonical = service_url(service[:slug])
    
    # Set instance variables for layout
    @page_title = build_full_title(title)
    @meta_description = description
    @meta_keywords = keywords.join(', ')
    @canonical_url = canonical
    @robots = 'index, follow'
    @og_title = title
    @og_description = description
    @og_image = default_og_image
    @twitter_title = title
    @twitter_description = description
    @twitter_image = default_og_image
  end

  def set_meta_tags_for_case_study(case_study)
    title = "Case Study: #{case_study[:title]}"
    description = case_study[:description] || "Learn how Uprising Software helped #{case_study[:client]} achieve their development goals with AI-enhanced software development."
    keywords = generate_case_study_keywords(case_study)
    canonical = case_study_url(case_study[:slug])
    
    # Set instance variables for layout
    @page_title = build_full_title(title)
    @meta_description = description
    @meta_keywords = keywords.join(', ')
    @canonical_url = canonical
    @robots = 'index, follow'
    @og_title = title
    @og_description = description
    @og_image = case_study[:image] || default_og_image
    @twitter_title = title
    @twitter_description = description
    @twitter_image = case_study[:image] || default_og_image
  end

  def set_structured_data(schema_type, data = {})
    case schema_type
    when :organization
      @structured_data = organization_schema.to_json
    when :service
      @structured_data = service_schema(data).to_json
    when :blog_post
      @structured_data = blog_post_schema(data).to_json
    when :breadcrumbs
      @breadcrumb_data = breadcrumb_schema(data).to_json
    end
  end

  # Schema.org structured data methods
  def organization_schema
    {
      "@context": "https://schema.org",
      "@type": "Organization",
      "name": "Uprising Software",
      "url": root_url,
      "logo": {
        "@type": "ImageObject",
        "url": "#{root_url}icon-512.png"
      },
      "description": "AI-enhanced software development consultancy specializing in Rails applications, rapid prototyping, and technical architecture.",
      "foundingDate": "2024",
      "founder": {
        "@type": "Person",
        "name": "Uprising Software Team"
      },
      "contactPoint": {
        "@type": "ContactPoint",
        "contactType": "Customer Service",
        "url": contact_url,
        "availableLanguage": ["English"]
      },
      "areaServed": ["Spain", "United Kingdom", "Remote"],
      "serviceType": [
        "AI Software Development",
        "Rails Consulting",
        "Technical Architecture",
        "MVP Development",
        "Code Modernization",
        "Performance Optimization"
      ],
      "sameAs": [
        "https://linkedin.com/company/uprising-software",
        "https://github.com/uprising-software"
      ]
    }
  end

  def service_schema(service)
    {
      "@context": "https://schema.org",
      "@type": "Service",
      "name": service[:title],
      "description": service[:description],
      "provider": {
        "@type": "Organization",
        "name": "Uprising Software",
        "url": root_url
      },
      "serviceType": service[:title],
      "areaServed": ["Spain", "United Kingdom", "Remote"],
      "url": service_url(service[:slug])
    }
  end

  def blog_post_schema(blog_post)
    {
      "@context": "https://schema.org",
      "@type": "BlogPosting",
      "headline": blog_post.title,
      "description": blog_post.excerpt,
      "author": {
        "@type": "Organization",
        "name": "Uprising Software",
        "url": root_url
      },
      "publisher": {
        "@type": "Organization",
        "name": "Uprising Software",
        "url": root_url,
        "logo": {
          "@type": "ImageObject",
          "url": "#{root_url}icon-512.png"
        }
      },
      "datePublished": blog_post.published_at&.iso8601,
      "dateModified": blog_post.updated_at&.iso8601,
      "url": blog_post_url(blog_post),
      "image": blog_post.featured_image_url || default_og_image,
      "articleSection": blog_post.category_label,
      "keywords": blog_post.seo_keywords&.join(', ') || generate_blog_keywords(blog_post)
    }
  end

  def breadcrumb_schema(breadcrumbs)
    {
      "@context": "https://schema.org",
      "@type": "BreadcrumbList",
      "itemListElement": breadcrumbs.map.with_index do |crumb, index|
        {
          "@type": "ListItem",
          "position": index + 1,
          "name": crumb[:name],
          "item": crumb[:url]
        }
      end
    }
  end

  # Helper methods
  def build_full_title(title)
    if title.present?
      "#{title} | Uprising Software"
    else
      "Uprising Software - AI-Enhanced Software Development"
    end
  end

  def default_page_description
    "Ship production-ready code 3x faster with AI-enhanced software development. Expert Rails consulting, MVP development, and technical architecture services."
  end

  def default_service_description
    "Leverage our expertise in AI-enhanced development practices to accelerate your project delivery and improve code quality."
  end

  def default_og_image
    "#{root_url}images/og-default.png"
  end

  def generate_service_keywords(service)
    base_keywords = [
      'AI software development',
      'Rails consulting services',
      'technical consulting',
      'software architecture'
    ]
    
    service_specific = case service[:slug]
    when 'ai-accelerated-development'
      ['AI development', 'machine learning integration', 'automated development']
    when 'rapid-prototyping'
      ['MVP development', 'rapid prototyping', 'startup consulting']
    when 'technical-architecture'
      ['system architecture', 'scalable systems', 'technical design']
    when 'code-modernization'
      ['legacy modernization', 'code refactoring', 'system migration']
    when 'technical-advisory'
      ['CTO services', 'technical strategy', 'engineering leadership']
    when 'performance-optimization'
      ['performance tuning', 'scalability optimization', 'system optimization']
    else
      []
    end
    
    (base_keywords + service_specific).uniq
  end

  def generate_case_study_keywords(case_study)
    [
      'case study',
      'software development',
      'client success',
      'Rails consulting',
      'AI development',
      case_study[:client]&.downcase,
      case_study[:industry]&.downcase
    ].compact.uniq
  end

  def generate_blog_keywords(blog_post)
    base_keywords = [
      'software development',
      'technical insights',
      'AI development',
      'Rails consulting'
    ]
    
    category_keywords = case blog_post.category
    when 'ai_development'
      ['artificial intelligence', 'machine learning', 'AI programming']
    when 'technical_deep_dives'
      ['technical tutorial', 'programming guide', 'development best practices']
    when 'industry_best_practices'
      ['software engineering', 'development methodology', 'coding standards']
    when 'client_success_stories'
      ['case study', 'client results', 'project success']
    else
      []
    end
    
    (base_keywords + category_keywords).uniq.join(', ')
  end
end
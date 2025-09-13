# frozen_string_literal: true

SitemapGenerator::Sitemap.default_host = ENV.fetch('SITEMAP_DEFAULT_HOST', 'https://uprisingsoftware.com')
SitemapGenerator::Sitemap.public_path = 'tmp/'
SitemapGenerator::Sitemap.sitemaps_host = ENV.fetch('SITEMAP_HOST', 'https://uprisingsoftware.com')
SitemapGenerator::Sitemap.sitemaps_path = 'sitemaps/'
SitemapGenerator::Sitemap.create_index = true
SitemapGenerator::Sitemap.compress = :all_but_first

SitemapGenerator::Sitemap.create do
  # Homepage - highest priority for conversions
  add root_path, priority: 1.0, changefreq: 'weekly', lastmod: Time.current
  
  # Main navigation pages - high priority for SEO
  add services_path, priority: 0.9, changefreq: 'monthly', lastmod: Time.current
  add case_studies_path, priority: 0.8, changefreq: 'monthly', lastmod: Time.current
  add blog_posts_path, priority: 0.8, changefreq: 'daily', lastmod: Time.current
  add approach_path, priority: 0.7, changefreq: 'monthly', lastmod: Time.current
  add contact_path, priority: 0.8, changefreq: 'monthly', lastmod: Time.current
  
  # Services pages
  services = [
    'ai-accelerated-development',
    'rapid-prototyping',
    'technical-architecture',
    'code-modernization',
    'technical-advisory',
    'performance-optimization'
  ]
  
  services.each do |service_slug|
    add service_path(service_slug), priority: 0.8, changefreq: 'monthly', lastmod: Time.current
  end
  
  # Case studies - important for credibility and SEO
  case_studies = [
    'deliveroo-scaling',
    'bp-code-review',
    'uk-government-transformation'
  ]
  
  case_studies.each do |case_study_slug|
    add case_study_path(case_study_slug), priority: 0.7, changefreq: 'yearly', lastmod: Time.current
  end

  # Blog posts - dynamic content with high SEO value
  BlogPost.published.find_each do |blog_post|
    add blog_post_path(blog_post), 
        priority: 0.6, 
        changefreq: 'monthly',
        lastmod: blog_post.updated_at
  end
  
  # Blog categories - for category-specific SEO targeting
  blog_categories = ['ai_development', 'technical_deep_dives', 'industry_best_practices', 'client_success_stories']
  blog_categories.each do |category|
    # Use correct path with category parameter
    add blog_posts_path(category: category), 
        priority: 0.5, 
        changefreq: 'weekly',
        lastmod: BlogPost.published.by_category(category).maximum(:updated_at) || Time.current
  end
  
  # Legal and compliance pages - lower priority but necessary
  add privacy_policy_path, priority: 0.3, changefreq: 'yearly', lastmod: Time.current
  add terms_path, priority: 0.3, changefreq: 'yearly', lastmod: Time.current
end

# Ping search engines in production to notify of updates
if Rails.env.production?
  SitemapGenerator::Sitemap.ping_search_engines("#{SitemapGenerator::Sitemap.default_host}/sitemap.xml")
end
class PagesController < ApplicationController
  include MetaTaggable
  
  before_action :store_utm_params, only: [:home]

  def home
    @recent_blog_posts = BlogPost.published.recent.limit(3)
    set_meta_tags_for_page(
      title: 'AI-Enhanced Software Development | Ship Production-Ready Code 3x Faster',
      description: 'Ship production-ready code 3x faster with AI-enhanced development. Expert Rails consulting, rapid prototyping, and technical architecture. Professional software consultancy serving Spain, UK, and remote clients.',
      keywords: [
        'AI software development',
        'Rails consulting services',
        'technical co-founder as a service',
        'MVP development agency',
        'AI-enhanced development',
        'rapid prototyping',
        'technical architecture',
        'software consultant Spain',
        'software consultant UK',
        'remote software engineering'
      ]
    )
    
    set_structured_data(:organization)
  end

  def approach
    set_meta_tags_for_page(
      title: 'Our Approach to Software Development',
      description: 'Learn how we leverage AI-augmented development practices to deliver enterprise-grade solutions with exceptional speed and quality.',
      keywords: ['software development approach', 'AI development', 'agile methodology']
    )
  end

  def privacy_policy
    set_meta_tags_for_page(
      title: 'Privacy Policy',
      description: 'Uprising Software privacy policy and data handling practices.'
    )
  end

  def terms
    set_meta_tags_for_page(
      title: 'Terms of Service',
      description: 'Terms and conditions for Uprising Software services.'
    )
  end
end
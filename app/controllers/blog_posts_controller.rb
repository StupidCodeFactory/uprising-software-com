class BlogPostsController < ApplicationController
  include MetaTaggable
  
  before_action :find_blog_post, only: [:show]

  def index
    @blog_posts = BlogPost.published
    @blog_posts = @blog_posts.by_category(params[:category]) if params[:category].present?
    @blog_posts = @blog_posts.recent.page(params[:page])
    
    @categories = BlogPost.distinct.pluck(:category).compact
    @related_services = [] # TODO: Add services data later
    
    if params[:category].present?
      page_title = "#{@blog_posts.first&.category_label} Insights"
      category_description = generate_category_description(params[:category])
      category_keywords = generate_category_keywords(params[:category])
    else
      page_title = 'Technical Insights & Software Development Blog'
      category_description = 'Expert insights on AI-enhanced software development, technical architecture, Rails consulting, and industry best practices from Uprising Software.'
      category_keywords = [
        'software development blog',
        'AI development insights',
        'technical insights',
        'Rails consulting blog',
        'software engineering',
        'technical tutorials',
        'development best practices'
      ]
    end
    
    set_meta_tags_for_page(
      title: page_title,
      description: category_description,
      keywords: category_keywords
    )
    
    # Set breadcrumbs
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Insights', url: blog_posts_url }
    ]
    breadcrumbs << { name: @blog_posts.first&.category_label, url: blog_posts_url(category: params[:category]) } if params[:category].present?
    set_structured_data(:breadcrumbs, breadcrumbs)
  end

  def show
    @blog_post.increment_views!
    @related_posts = @blog_post.related_posts(limit: 3)
    
    set_meta_tags_for_blog_post(@blog_post)
    set_structured_data(:blog_post, @blog_post)
    
    # Set breadcrumbs for blog post
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Insights', url: blog_posts_url },
      { name: @blog_post.category_label, url: blog_posts_url(category: @blog_post.category) },
      { name: @blog_post.title, url: blog_post_url(@blog_post) }
    ]
    set_structured_data(:breadcrumbs, breadcrumbs)
  end

  private

  def find_blog_post
    @blog_post = BlogPost.published.friendly.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to blog_posts_path, alert: 'Blog post not found'
  end
  
  def generate_category_description(category)
    case category
    when 'ai_development'
      'Explore cutting-edge AI development techniques, machine learning integration, and artificial intelligence best practices for modern software development.'
    when 'technical_deep_dives'
      'Deep technical tutorials and programming guides covering advanced software engineering concepts, frameworks, and development methodologies.'
    when 'industry_best_practices'
      'Software engineering best practices, development methodologies, coding standards, and industry insights for professional developers.'
    when 'client_success_stories'
      'Real-world case studies and client success stories showcasing our AI-enhanced development approach and project outcomes.'
    else
      'Expert insights on AI-enhanced software development, technical architecture, and industry best practices.'
    end
  end
  
  def generate_category_keywords(category)
    base_keywords = ['software development', 'technical insights', 'Rails consulting']
    
    category_specific = case category
    when 'ai_development'
      ['AI development', 'machine learning', 'artificial intelligence', 'AI programming']
    when 'technical_deep_dives'
      ['technical tutorial', 'programming guide', 'software engineering', 'development best practices']
    when 'industry_best_practices'
      ['development methodology', 'coding standards', 'software engineering', 'best practices']
    when 'client_success_stories'
      ['case study', 'client results', 'project success', 'development outcomes']
    else
      ['technical blog', 'software development insights']
    end
    
    base_keywords + category_specific
  end
end
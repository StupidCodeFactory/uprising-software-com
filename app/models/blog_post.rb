class BlogPost < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: [:slugged]

  validates :title, presence: true, length: { maximum: 200 }
  validates :content, presence: true
  validates :excerpt, length: { maximum: 500 }
  validates :category, presence: true, inclusion: { 
    in: ['ai-in-software-development', 'technical-deep-dives', 'industry-best-practices', 'client-success-stories'] 
  }
  validates :status, inclusion: { in: ['draft', 'published', 'archived'] }

  scope :published, -> { where(status: 'published').where('published_at <= ?', Time.current) }
  scope :drafted, -> { where(status: 'draft') }
  scope :by_category, ->(category) { where(category: category) }
  scope :recent, -> { order(published_at: :desc, created_at: :desc) }
  scope :popular, -> { order(views_count: :desc) }

  before_save :set_published_at, if: :publishing?
  before_save :extract_excerpt, if: :content_changed?

  def published?
    status == 'published' && published_at && published_at <= Time.current
  end

  def should_generate_new_friendly_id?
    title_changed? || super
  end

  def category_label
    category.humanize
  end

  def reading_time
    words = content.to_s.split.size
    (words / 200.0).ceil # Assuming 200 words per minute
  end

  def increment_views!
    increment!(:views_count)
  end

  def seo_title
    seo_metadata&.dig('title') || title
  end

  def seo_description
    seo_metadata&.dig('description') || excerpt
  end

  def seo_keywords
    seo_metadata&.dig('keywords') || []
  end

  def related_posts(limit: 3)
    # Find related posts using category and keyword matching
    related = BlogPost.published.where.not(id: id)
    
    # First priority: same category
    same_category = related.where(category: category).limit(limit)
    
    # If we don't have enough from same category, fill with other posts
    if same_category.count < limit
      other_posts = related.where.not(category: category)
                           .order('RANDOM()') # PostgreSQL
                           .limit(limit - same_category.count)
      related = same_category.to_a + other_posts.to_a
    else
      related = same_category.limit(limit).to_a
    end
    
    related.shuffle.take(limit)
  end

  private

  def publishing?
    status_changed? && status == 'published' && status_was != 'published'
  end

  def set_published_at
    self.published_at = Time.current if published_at.blank?
  end

  def extract_excerpt
    return if excerpt.present?
    
    # Extract first paragraph or first 500 characters
    plain_text = ActionView::Base.full_sanitizer.sanitize(content)
    self.excerpt = plain_text.truncate(500)
  end
end
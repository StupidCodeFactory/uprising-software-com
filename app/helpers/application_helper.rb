module ApplicationHelper
  def page_title(title = nil)
    base_title = "Uprising Software - AI-Accelerated Development"
    return base_title if title.blank?
    
    "#{title} | #{base_title}"
  end

  def page_description(description = nil)
    default_description = "Ship production-ready code 3x faster with AI-enhanced software development. Expert Rails consulting, rapid prototyping, and technical architecture for growing companies."
    description.presence || default_description
  end

  def current_page_class(path)
    'active' if request.path == path
  end

  def service_icon_class(service_slug)
    case service_slug
    when 'ai-accelerated-development'
      'fas fa-robot'
    when 'rapid-prototyping'
      'fas fa-rocket'
    when 'technical-architecture'
      'fas fa-sitemap'
    when 'code-modernization'
      'fas fa-sync-alt'
    when 'technical-advisory'
      'fas fa-user-tie'
    when 'performance-optimization'
      'fas fa-tachometer-alt'
    else
      'fas fa-cog'
    end
  end

  def format_date(date)
    return '' if date.blank?
    
    date.strftime('%B %d, %Y')
  end

  def format_datetime(datetime)
    return '' if datetime.blank?
    
    datetime.strftime('%B %d, %Y at %I:%M %p')
  end

  def status_badge_class(status)
    case status.to_s.downcase
    when 'new', 'draft'
      'badge-primary'
    when 'published', 'active', 'qualified'
      'badge-success'
    when 'contacted', 'proposal_sent'
      'badge-warning'
    when 'closed_won'
      'badge-success'
    when 'closed_lost', 'archived', 'unsubscribed'
      'badge-danger'
    else
      'badge-secondary'
    end
  end

  def turbo_frame_tag_if(condition, id, **options, &block)
    if condition
      turbo_frame_tag(id, **options, &block)
    else
      capture(&block)
    end
  end
end

module BlogPostsHelper
  def markdown_to_html(content)
    return '' if content.blank?
    
    renderer = Redcarpet::Render::HTML.new(
      filter_html: true,
      no_images: false,
      no_links: false,
      no_styles: true,
      safe_links_only: true,
      with_toc_data: true,
      hard_wrap: true
    )
    
    markdown = Redcarpet::Markdown.new(
      renderer,
      autolink: true,
      tables: true,
      underline: true,
      highlight: true,
      strikethrough: true,
      superscript: true,
      no_intra_emphasis: true,
      fenced_code_blocks: true
    )
    
    html = markdown.render(content)
    # Add syntax highlighting
    html = add_syntax_highlighting(html)
    html.html_safe
  end

  def blog_post_category_label(category)
    case category
    when 'ai-in-software-development'
      'AI in Software Development'
    when 'technical-deep-dives'
      'Technical Deep Dives'
    when 'industry-best-practices'
      'Industry Best Practices'
    when 'client-success-stories'
      'Client Success Stories'
    else
      category.humanize
    end
  end

  def reading_time_text(reading_time)
    if reading_time == 1
      '1 min read'
    else
      "#{reading_time} min read"
    end
  end

  def blog_post_excerpt(content, length = 160)
    return '' if content.blank?
    
    plain_text = ActionView::Base.full_sanitizer.sanitize(content)
    truncate(plain_text, length: length, separator: ' ')
  end

  private

  def add_syntax_highlighting(html)
    doc = Nokogiri::HTML::DocumentFragment.parse(html)
    
    doc.css('pre code').each do |code|
      # Try to detect language from class attribute
      language = code['class']&.gsub('language-', '') || 'text'
      
      begin
        formatter = Rouge::Formatters::HTML.new(css_class: 'highlight')
        lexer = Rouge::Lexer.find(language) || Rouge::Lexers::PlainText.new
        highlighted = formatter.format(lexer.lex(code.content))
        
        # Create a new div with highlight class to wrap the code
        highlight_div = doc.document.create_element('div', class: 'highlight')
        highlight_div.inner_html = highlighted
        
        # Replace the pre element with our highlighted div
        code.parent.replace(highlight_div)
      rescue StandardError => e
        # If highlighting fails, leave the code as is but ensure proper styling
        code.parent.add_class('highlight') if code.parent.name == 'pre'
      end
    end
    
    doc.to_html
  end
end
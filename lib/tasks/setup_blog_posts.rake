namespace :blog do
  desc "Create sample blog posts from content files"
  task create_posts: :environment do
    # Define blog posts from our content files
    blog_posts = [
      {
        title: "AI-Powered Pair Programming: The Complete Guide to 3x Development Speed",
        category: "ai-in-software-development",
        excerpt: "Learn how to leverage AI-powered pair programming to deliver production-ready code 3x faster. Real case studies, code examples, and implementation strategies from 50+ client projects.",
        content_file: "content/blog/ai-powered-pair-programming-guide.md",
        published_at: 2.weeks.ago
      },
      {
        title: "Scaling Rails Applications to Millions of Users: A Complete Engineering Guide",
        category: "technical-deep-dives", 
        excerpt: "In-depth technical analysis of scaling Rails applications using Deliveroo as a case study. Database optimization, caching strategies, and performance monitoring techniques.",
        content_file: "content/blog/scaling-rails-to-millions.md",
        published_at: 3.weeks.ago
      },
      {
        title: "Building Production-Ready MVPs: A Technical Guide to Sustainable Rapid Development",
        category: "industry-best-practices",
        excerpt: "Complete guide to building MVPs that scale from prototype to production. Features a detailed fintech startup case study that raised €2M Series A funding.",
        content_file: "content/blog/building-production-ready-mvps.md", 
        published_at: 1.week.ago
      }
    ]
    
    blog_posts.each do |post_data|
      # Check if post already exists
      existing_post = BlogPost.find_by(title: post_data[:title])
      
      if existing_post
        puts "Blog post '#{post_data[:title]}' already exists with slug: #{existing_post.slug}"
        next
      end
      
      # Read content from file
      content_path = Rails.root.join(post_data[:content_file])
      if File.exist?(content_path)
        content = File.read(content_path)
      else
        puts "Warning: Content file not found: #{post_data[:content_file]}"
        content = "Content coming soon..."
      end
      
      # Create blog post
      blog_post = BlogPost.create!(
        title: post_data[:title],
        content: content,
        excerpt: post_data[:excerpt],
        category: post_data[:category],
        status: 'published',
        published_at: post_data[:published_at],
        views_count: rand(50..500) # Random view count for demo
      )
      
      puts "Created blog post: '#{blog_post.title}' with slug: #{blog_post.slug}"
    end
    
    puts "\nBlog post summary:"
    BlogPost.all.each do |post|
      puts "- #{post.title} (#{post.slug}) - #{post.status}"
    end
  end
  
  desc "Regenerate slugs for all blog posts"
  task regenerate_slugs: :environment do
    BlogPost.find_each do |post|
      old_slug = post.slug
      post.slug = nil
      post.save!
      puts "#{post.title}: #{old_slug} -> #{post.slug}"
    end
  end
  
  desc "Check FriendlyId setup"
  task check_friendly_id: :environment do
    puts "FriendlyId configuration:"
    puts "- Configuration loaded: #{FriendlyId.defaults.present?}"
    
    puts "\nBlogPost FriendlyId setup:"
    puts "- friendly_id source: :title"
    puts "- uses: #{BlogPost.friendly_id_config.use}"
    
    if BlogPost.any?
      sample_post = BlogPost.first
      puts "\nSample blog post:"
      puts "- Title: #{sample_post.title}"
      puts "- Slug: #{sample_post.slug}"
      puts "- Friendly find works: #{BlogPost.friendly.find(sample_post.slug).present?}"
    else
      puts "\nNo blog posts found. Run 'rails blog:create_posts' first."
    end
  end
end
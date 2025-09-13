# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create an admin user (in production, this should be done through OAuth)
if Rails.env.development?
  admin_user = User.find_or_create_by(email: 'admin@uprisingsoftware.com') do |user|
    user.name = 'Admin User'
    user.password = 'password123'
    user.password_confirmation = 'password123'
  end
  
  puts "Created admin user: #{admin_user.email}" if admin_user.persisted?
end

# Create sample blog posts for development
if Rails.env.development?
  blog_categories = [
    'ai-in-software-development',
    'technical-deep-dives', 
    'industry-best-practices',
    'client-success-stories'
  ]
  
  sample_posts = [
    {
      title: 'AI-Powered Pair Programming: The Future is Here',
      category: 'ai-in-software-development',
      content: '# AI-Powered Pair Programming

AI is revolutionizing how we write code. Learn how to leverage tools like GitHub Copilot and ChatGPT to increase your development velocity by 3x.

## Key Benefits

- Faster code completion
- Reduced debugging time  
- Better code quality
- Accelerated learning

## Getting Started

Start with these essential AI tools and gradually integrate them into your workflow.',
      excerpt: 'Discover how AI-powered development tools can increase your coding velocity by 3x.',
      status: 'published',
      published_at: 1.week.ago
    },
    {
      title: 'Scaling Rails Applications to Handle Millions of Users',
      category: 'technical-deep-dives',
      content: '# Scaling Rails Applications

From thousands to millions of users - here\'s how we helped our clients scale their Rails applications.

## Performance Optimization Strategies

- Database query optimization
- Caching strategies
- Background job processing
- CDN implementation

## Real-World Results

Our client saw a 400% improvement in response times.',
      excerpt: 'Learn the strategies we use to scale Rails applications from thousands to millions of users.',
      status: 'published',
      published_at: 2.weeks.ago
    },
    {
      title: 'How We Delivered an MVP in 30 Days Using AI',
      category: 'client-success-stories',
      content: '# 30-Day MVP Success Story

When our client needed a working prototype in just 30 days, we leveraged AI-enhanced development to deliver on time.

## The Challenge

- Tight deadline
- Complex requirements
- Limited budget

## Our Solution

AI-powered code generation, automated testing, and rapid prototyping.',
      excerpt: 'How we used AI-enhanced development to deliver a complete MVP in just 30 days.',
      status: 'published',
      published_at: 3.weeks.ago
    }
  ]
  
  sample_posts.each do |post_data|
    BlogPost.find_or_create_by(title: post_data[:title]) do |post|
      post.category = post_data[:category]
      post.content = post_data[:content]
      post.excerpt = post_data[:excerpt]
      post.status = post_data[:status]
      post.published_at = post_data[:published_at]
      post.seo_metadata = {
        'title' => post_data[:title],
        'description' => post_data[:excerpt],
        'keywords' => ['AI development', 'Rails consulting', 'software development']
      }
    end
  end
  
  puts "Created #{BlogPost.count} blog posts"
end

puts "Seeds completed successfully!"

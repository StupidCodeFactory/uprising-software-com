require 'rails_helper'

RSpec.describe 'Admin Functionality', type: :system do
  before do
    # Skip authentication for testing by stubbing the base controller method
    allow_any_instance_of(Admin::BaseController).to receive(:ensure_admin_access!)
  end

  describe 'Blog Post Management' do

    it 'allows creating a new blog post' do
      puts "\n=== Testing Blog Post Creation ==="
      
      visit admin_blog_posts_path
      expect(page).to have_content('Blog Posts')
      
      click_link 'New Post'
      expect(page).to have_current_path(new_admin_blog_post_path)
      expect(page).to have_content('New Blog Post')
      
      # Fill out the form
      fill_in 'Title', with: 'Test Blog Post Title'
      select 'AI in Software Development', from: 'Category'
      fill_in 'blog_post_content', with: 'This is test content for the blog post.'
      fill_in 'Excerpt', with: 'This is a test excerpt'
      select 'Published', from: 'Status'
      
      # Submit the form
      click_button 'Create Post'
      
      # Debug: Print current path and page content
      puts "Current path: #{current_path}"
      puts "Page content includes: #{page.has_content?('Test Blog Post Title')}"
      
      # Check if post was created in database first
      created_post = BlogPost.find_by(title: 'Test Blog Post Title')
      puts "Post created: #{created_post.present?}"
      puts "Post details: #{created_post.inspect}" if created_post
      
      # Should redirect to show page or index
      expect(page).to have_content('Test Blog Post Title')
      
      # Verify post was created in database
      expect(created_post).to be_present
      expect(created_post.content).to eq('This is test content for the blog post.')
      expect(created_post.category).to eq('ai-in-software-development')
      expect(created_post.status).to eq('published')
      
      puts "✅ Blog post creation successful"
    end

    it 'allows editing an existing blog post' do
      puts "\n=== Testing Blog Post Editing ==="
      
      # Create blog post within the test to ensure it's committed to the database
      existing_blog_post = BlogPost.create!(
        title: 'Existing Test Post',
        content: 'This is existing content for testing edits',
        excerpt: 'Test excerpt for existing post',
        status: 'draft',
        category: 'ai-in-software-development'
      )
      puts "Created blog post with slug: #{existing_blog_post.slug}"
      
      
      # First, let's test that we can directly access the edit page
      # Use ID for test reliability
      visit edit_admin_blog_post_path(existing_blog_post.id)
      expect(page).to have_current_path(edit_admin_blog_post_path(existing_blog_post.id))
      expect(page).to have_content('Edit Blog Post')
      
      # Verify form is pre-filled
      expect(page).to have_field('Title', with: existing_blog_post.title)
      expect(page).to have_field('blog_post_content', with: existing_blog_post.content)
      
      # Make changes
      fill_in 'Title', with: 'Updated Test Post Title'
      fill_in 'blog_post_content', with: 'Updated content for the blog post.'
      select 'Published', from: 'Status'
      
      # Submit the form
      click_button 'Update Post'
      
      # Should redirect and show updated content
      expect(page).to have_content('Updated Test Post Title')
      
      # Verify post was updated in database
      existing_blog_post.reload
      expect(existing_blog_post.title).to eq('Updated Test Post Title')
      expect(existing_blog_post.content).to eq('Updated content for the blog post.')
      expect(existing_blog_post.status).to eq('published')
      
      puts "✅ Blog post editing successful"
    end

    it 'allows viewing blog post details' do
      puts "\n=== Testing Blog Post Show Page ==="
      
      # Create blog post within the test to ensure it's committed to the database
      existing_blog_post = BlogPost.create!(
        title: 'Test Show Post',
        content: 'This is content for show page testing',
        excerpt: 'Test excerpt for show page',
        status: 'published',
        category: 'ai-in-software-development'
      )
      
      visit admin_blog_post_path(existing_blog_post.id)
      expect(page).to have_content(existing_blog_post.title)
      expect(page).to have_content(existing_blog_post.content)
      
      puts "✅ Blog post show page working"
    end
  end

  describe 'Inquiry Management' do

    it 'displays inquiries list' do
      puts "\n=== Testing Inquiries Index ==="
      
      # Create inquiry within the test to ensure it's committed to the database
      existing_inquiry = Inquiry.create!(
        name: 'John Doe',
        email: 'john@example.com',
        message: 'I need help with my Rails application',
        project_type: 'ai-accelerated-development',
        budget_range: '25k-50k'
      )
      
      visit admin_inquiries_path
      expect(page).to have_content('Inquiries')
      expect(page).to have_content(existing_inquiry.name)
      expect(page).to have_content(existing_inquiry.email)
      
      puts "✅ Inquiries index working"
    end

    it 'allows viewing inquiry details' do
      puts "\n=== Testing Inquiry Show Page ==="
      
      # Create inquiry within the test to ensure it's committed to the database
      existing_inquiry = Inquiry.create!(
        name: 'Jane Smith',
        email: 'jane@example.com',
        message: 'I need consulting for my startup',
        project_type: 'technical-architecture',
        budget_range: 'under-25k'
      )
      
      visit admin_inquiry_path(existing_inquiry.id)
      expect(page).to have_content(existing_inquiry.name)
      expect(page).to have_content(existing_inquiry.email)
      expect(page).to have_content(existing_inquiry.message)
      
      puts "✅ Inquiry show page working"
    end
  end

  describe 'Admin Dashboard' do
    it 'displays dashboard with navigation' do
      puts "\n=== Testing Admin Dashboard ==="
      
      visit admin_root_path
      expect(page).to have_content('Admin Dashboard')
      
      # Check navigation links are present
      expect(page).to have_link('Blog Posts')
      expect(page).to have_link('Inquiries')
      expect(page).to have_link('View Site')
      
      puts "✅ Admin dashboard working"
    end
  end

  describe 'Navigation Between Pages' do
    it 'allows seamless navigation between admin sections' do
      puts "\n=== Testing Admin Navigation ==="
      
      # Start at dashboard
      visit admin_root_path
      expect(page).to have_content('Admin Dashboard')
      
      # Navigate to blog posts
      click_link 'Blog Posts'
      expect(page).to have_current_path(admin_blog_posts_path)
      expect(page).to have_content('Blog Posts')
      
      # Navigate to inquiries
      click_link 'Inquiries'
      expect(page).to have_current_path(admin_inquiries_path)
      expect(page).to have_content('Inquiries')
      
      # Navigate back to dashboard
      click_link 'Dashboard'
      expect(page).to have_current_path(admin_root_path)
      expect(page).to have_content('Admin Dashboard')
      
      puts "✅ Admin navigation working"
    end
  end

  after do |example|
    if example.exception
      puts "\n!!! Test failed: #{example.exception.message}"
      save_screenshot("error_#{example.description.parameterize}.png")
    end
  end
end
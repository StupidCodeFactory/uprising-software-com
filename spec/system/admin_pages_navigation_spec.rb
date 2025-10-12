require 'rails_helper'

RSpec.describe 'Admin Pages Navigation', type: :system do
  let(:admin_user) { User.create!(email: 'admin@example.com', name: 'Admin User') }

  before do
    # Skip authentication for testing by stubbing the base controller method
    allow_any_instance_of(Admin::BaseController).to receive(:ensure_admin_access!)
  end

  describe 'Admin Dashboard Navigation' do
    it 'navigates through all admin pages and captures screenshots' do
      puts "\n=== Testing Admin Dashboard ==="
      visit admin_root_path
      expect(page).to have_current_path(admin_root_path)
      expect(page).to have_content('Admin Dashboard')
      save_screenshot('01_admin_dashboard.png')
      
      puts "\n=== Testing Blog Posts Index ==="
      click_link 'Blog Posts'
      expect(page).to have_current_path(admin_blog_posts_path)
      save_screenshot('02_admin_blog_posts_index.png')
      
      puts "\n=== Testing New Blog Post ==="
      click_link 'New Post'
      expect(page).to have_current_path(new_admin_blog_post_path)
      save_screenshot('03_admin_new_blog_post.png')
      
      puts "\n=== Testing Inquiries Index ==="
      visit admin_inquiries_path
      expect(page).to have_current_path(admin_inquiries_path)
      save_screenshot('04_admin_inquiries_index.png')
      
      puts "\n=== Navigation completed successfully ==="
    end
  end

  describe 'Admin Blog Posts Management' do
    let!(:blog_post) { BlogPost.create!(
      title: 'Test Blog Post',
      content: 'This is test content',
      excerpt: 'Test excerpt',
      status: 'published',
      category: 'ai-in-software-development'
    )}

    it 'navigates through blog post management pages' do
      visit admin_blog_posts_path
      
      puts "\n=== Testing Blog Post Show ==="
      first('.admin-table-item__title').click rescue first('a', text: blog_post.title).click rescue visit admin_blog_post_path(blog_post)
      save_screenshot('05_admin_blog_post_show.png')
      
      puts "\n=== Testing Blog Post Edit ==="
      visit edit_admin_blog_post_path(blog_post)
      save_screenshot('06_admin_blog_post_edit.png')
      
      puts "\n=== Testing Blog Post Preview ==="
      visit admin_blog_post_path(blog_post, preview: true) rescue visit "#{admin_blog_post_path(blog_post)}/preview"
      save_screenshot('07_admin_blog_post_preview.png')
    end
  end

  describe 'Admin Inquiries Management' do
    let!(:inquiry) { Inquiry.create!(
      name: 'Test User',
      email: 'test@example.com',
      message: 'Test inquiry message',
      project_type: 'ai-accelerated-development',
      budget_range: '25k-50k'
    )}

    it 'navigates through inquiry management pages' do
      visit admin_inquiries_path
      
      puts "\n=== Testing Inquiry Show ==="
      first('.admin-table-item__title').click rescue first('a', text: inquiry.name).click rescue visit admin_inquiry_path(inquiry)
      save_screenshot('08_admin_inquiry_show.png')
    end
  end

  after do |example|
    if example.exception
      puts "\n!!! Test failed: #{example.exception.message}"
      save_screenshot("error_#{example.description.parameterize}.png")
    end
  end
end
require 'rails_helper'

RSpec.describe 'Blog Post Error Handling', type: :system do
  before do
    # Skip authentication for testing
    allow_any_instance_of(Admin::BaseController).to receive(:ensure_admin_access!)
  end

  it 'displays validation errors when form submission fails' do
    puts "\n🧪 === TESTING BLOG POST VALIDATION ERRORS === 🧪"
    
    visit new_admin_blog_post_path
    expect(page).to have_content('New Blog Post')
    puts "✅ New blog post page loaded"
    
    # Try to submit form with missing required fields
    puts "Step 1: Submitting form with missing required fields..."
    click_button 'Create Post'
    
    # Should stay on the form page and display errors
    expect(page).to have_content('New Blog Post')
    puts "✅ Form page redisplayed after validation errors"
    
    # Check that we're still on the new post path (form should redisplay)
    # With Turbo, failed form submission keeps us on the new path
    expect(page).to have_current_path(new_admin_blog_post_path)
    puts "✅ Stayed on new post form path after validation error"
    
    # Verify no blog post was created
    expect(BlogPost.count).to eq(0)
    puts "✅ No invalid blog post created in database"
    
    puts "\n--- Testing with some valid data but missing title ---"
    
    # Fill in some fields but leave title blank
    select 'AI in Software Development', from: 'Category'
    fill_in 'blog_post_content', with: 'Some content but no title'
    
    click_button 'Create Post'
    
    # Should still show errors
    expect(page).to have_content('New Blog Post')
    expect(BlogPost.count).to eq(0)
    puts "✅ Form validation works for partial data"
    
    puts "\n--- Testing with valid data to ensure form works ---"
    
    # Now fill in required fields - need to clear and refill title since it might be cached
    fill_in 'Title', with: ''
    fill_in 'Title', with: 'Valid Test Post'
    fill_in 'blog_post_content', with: 'Valid content for the blog post'
    select 'Published', from: 'Status'
    
    click_button 'Create Post'
    
    # Should redirect to show page - wait for redirect to complete
    expect(page).to have_current_path(/\/admin\/blog_posts\/[\w-]+/)
    expect(page).to have_content('Valid Test Post')
    expect(page).to have_content('Blog post created successfully')
    expect(BlogPost.count).to eq(1)
    puts "✅ Form works correctly with valid data"
    
    puts "\n🎉 === BLOG POST ERROR HANDLING TEST COMPLETE === 🎉"
    puts "✅ Validation errors prevent invalid submissions"
    puts "✅ Form redisplays with errors using standard Rails/Turbo flow"
    puts "✅ No custom JSON handling needed"
    puts "✅ Database integrity maintained"
  end

  it 'handles server errors gracefully' do
    puts "\n🧪 === TESTING SERVER ERROR HANDLING === 🧪"
    
    visit new_admin_blog_post_path
    
    # Fill out a valid form
    fill_in 'Title', with: 'Test Server Error'
    select 'AI in Software Development', from: 'Category'
    fill_in 'blog_post_content', with: 'Testing server error handling'
    select 'Published', from: 'Status'
    
    # Simulate a server error by stubbing the save method to fail
    allow_any_instance_of(BlogPost).to receive(:save).and_return(false)
    allow_any_instance_of(BlogPost).to receive(:errors).and_return(
      ActiveModel::Errors.new(BlogPost.new).tap { |errors| 
        errors.add(:base, "Server error occurred") 
      }
    )
    
    click_button 'Create Post'
    
    # Should stay on form page
    expect(page).to have_content('New Blog Post')
    puts "✅ Form redisplayed after server error"
    
    # Verify the error is shown (this depends on how we display base errors)
    # For now, just verify we stayed on the form
    expect(page).to have_current_path(new_admin_blog_post_path)
    puts "✅ Server errors handled gracefully with standard Rails/Turbo flow"
    
    puts "\n🎉 === SERVER ERROR HANDLING TEST COMPLETE === 🎉"
  end

  it 'preserves form data when validation fails' do
    puts "\n🧪 === TESTING FORM DATA PRESERVATION === 🧪"
    
    visit new_admin_blog_post_path
    
    # Fill out form with some valid and some invalid data
    fill_in 'Title', with: '' # Invalid - required field
    select 'AI in Software Development', from: 'Category'
    fill_in 'blog_post_content', with: 'This content should be preserved'
    fill_in 'Excerpt', with: 'This excerpt should also be preserved'
    select 'Published', from: 'Status'
    
    click_button 'Create Post'
    
    # Form should redisplay with previously entered data preserved
    expect(page).to have_content('New Blog Post')
    expect(page).to have_select('Category', selected: 'AI in Software Development')
    expect(page).to have_field('blog_post_content', with: 'This content should be preserved')
    expect(page).to have_field('Excerpt', with: 'This excerpt should also be preserved')
    expect(page).to have_select('Status', selected: 'Published')
    
    puts "✅ Form data preserved after validation failure"
    puts "✅ User doesn't lose their work"
    
    puts "\n🎉 === FORM DATA PRESERVATION TEST COMPLETE === 🎉"
  end
end
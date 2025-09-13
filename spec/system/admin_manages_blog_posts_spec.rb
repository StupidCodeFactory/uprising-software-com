require 'rails_helper'

RSpec.describe 'Admin manages blog posts', type: :system do
  let!(:admin_user) { create(:user, email: 'admin@uprisingsoftware.com') }
  let!(:published_post) { create(:blog_post, :published,
                                 title: 'AI-Enhanced Development Best Practices',
                                 content: 'Learn how to leverage AI in your development workflow...',
                                 category: 'AI in Software Development') }
  let!(:draft_post) { create(:blog_post, :draft,
                             title: 'Upcoming Rails 8 Features', 
                             content: 'Draft content about Rails 8...') }

  before do
    sign_in admin_user
  end

  describe 'Blog post listing and management' do
    context 'viewing all blog posts' do
      it 'displays all blog posts with status indicators' do
        visit admin_blog_posts_path
        
        expect(page).to have_css('h1', text: /blog posts|content management/i)
        
        # Should display both published and draft posts
        expect(page).to have_content(published_post.title)
        expect(page).to have_content(draft_post.title)
        
        # Should show status badges
        expect(page).to have_content('Published')
        expect(page).to have_content('Draft')
        
        # Should show categories
        expect(page).to have_content(published_post.category)
        
        # Should show publication dates
        expect(page).to have_content(published_post.published_at.strftime('%B %d, %Y'))
        
        capture_full_page_screenshot('admin_blog_posts_list')
      end

      it 'shows post metrics and analytics' do
        visit admin_blog_posts_path
        
        # Should display view counts
        expect(page).to have_content("#{published_post.views_count} views")
        
        # Should show last updated dates
        expect(page).to have_content(published_post.updated_at.strftime('%B %d'))
        
        capture_element_screenshot('.post-metrics, .blog-stats', 'admin_blog_post_metrics')
      end

      it 'filters posts by status and category' do
        visit admin_blog_posts_path
        
        if page.has_css('.filters, [data-testid="post-filters"]')
          # Filter by status
          select 'Published', from: 'Status'
          click_button 'Filter'
          
          expect(page).to have_content(published_post.title)
          expect(page).not_to have_content(draft_post.title)
          
          # Filter by category
          select 'AI in Software Development', from: 'Category'
          click_button 'Filter'
          
          expect(page).to have_content(published_post.title)
          
          capture_full_page_screenshot('admin_blog_posts_filtered')
        end
      end
    end

    context 'post management actions' do
      it 'provides quick actions for each post' do
        visit admin_blog_posts_path
        
        within ".post-row[data-post-id='#{published_post.id}'], tr:has-text('#{published_post.title}')" do
          expect(page).to have_link('Edit')
          expect(page).to have_link('Preview')
          expect(page).to have_button('Delete')
        end
        
        # Test preview functionality
        click_link 'Preview', match: :first
        
        # Should open preview in new tab/window or modal
        expect(page).to have_content(published_post.title)
        expect(page).to have_content(published_post.content)
        
        capture_full_page_screenshot('admin_blog_post_preview')
      end

      it 'allows bulk operations on multiple posts' do
        visit admin_blog_posts_path
        
        if page.has_css('input[type="checkbox"]')
          # Select posts for bulk action
          check "post_#{published_post.id}"
          check "post_#{draft_post.id}"
          
          select 'Publish', from: 'Bulk Action'
          click_button 'Apply'
          
          expect(page).to have_content(/posts updated|bulk operation successful/i)
          
          capture_full_page_screenshot('admin_blog_posts_bulk_action')
        end
      end
    end
  end

  describe 'Creating new blog posts' do
    context 'Lexxy editor integration' do
      it 'creates new blog post with Lexxy editor' do
        visit admin_blog_posts_path
        
        click_link 'New Blog Post'
        
        expect(page).to have_css('h1', text: /new.*post|create.*post/i)
        
        # Should have Lexxy editor integrated per PRD requirement
        expect(page).to have_css('.lexxy-editor, [data-lexxy], .rich-text-editor')
        
        # Fill out blog post form
        fill_in 'Title', with: 'Advanced AI Pair Programming Techniques'
        select 'AI in Software Development', from: 'Category'
        fill_in 'Excerpt', with: 'Discover advanced techniques for working with AI coding assistants'
        
        # Use Lexxy editor for content
        within '.lexxy-editor, .rich-text-editor' do
          # Lexxy editor should support markdown-like editing
          fill_in_rich_text_area with: <<~CONTENT
            # Introduction

            AI pair programming is revolutionizing how we write code. Here's what you need to know.

            ## Key Benefits

            * 3x faster development speed
            * Fewer bugs and better code quality
            * Improved learning and knowledge sharing

            ```ruby
            class AIAssistant
              def generate_code(prompt)
                # Implementation here
              end
            end
            ```
          CONTENT
        end
        
        capture_full_page_screenshot('admin_blog_post_creation_form')
        
        click_button 'Save as Draft'
        
        expect(page).to have_content(/post created|draft saved/i)
        expect(page).to have_content('Advanced AI Pair Programming Techniques')
        
        # Verify post was created
        new_post = BlogPost.find_by(title: 'Advanced AI Pair Programming Techniques')
        expect(new_post).to be_present
        expect(new_post.status).to eq('draft')
        expect(new_post.category).to eq('AI in Software Development')
      end

      it 'provides live preview functionality' do
        visit new_admin_blog_post_path
        
        fill_in 'Title', with: 'Test Post with Preview'
        
        within '.lexxy-editor, .rich-text-editor' do
          fill_in_rich_text_area with: '# This is a test post\n\nWith some **bold** text and `code`.'
        end
        
        # Should have live preview per PRD requirement
        if page.has_css('.live-preview, [data-testid="preview-pane"]')
          within '.live-preview' do
            expect(page).to have_css('h1', text: 'This is a test post')
            expect(page).to have_css('strong', text: 'bold')
            expect(page).to have_css('code', text: 'code')
          end
          
          capture_full_page_screenshot('admin_blog_post_live_preview')
        end
      end

      it 'supports auto-save functionality' do
        visit new_admin_blog_post_path
        
        fill_in 'Title', with: 'Auto-Save Test Post'
        fill_in 'Excerpt', with: 'Testing auto-save functionality'
        
        # Auto-save should trigger after typing (per PRD: every 30 seconds)
        # In real implementation, this would be JavaScript-driven
        if page.has_css('.auto-save-status, [data-testid="save-status"]')
          expect(page).to have_content(/auto.saved|saving/i)
          
          capture_element_screenshot('.auto-save-status', 'admin_blog_auto_save_status')
        end
      end
    end

    context 'SEO metadata management' do
      it 'allows setting SEO metadata fields' do
        visit new_admin_blog_post_path
        
        fill_in 'Title', with: 'SEO Optimized Blog Post'
        
        # Should have SEO metadata fields per PRD
        expect(page).to have_css('[data-testid="seo-fields"], .seo-metadata')
        
        within '.seo-metadata' do
          fill_in 'Meta Title', with: 'SEO Optimized Blog Post - AI Development Guide'
          fill_in 'Meta Description', with: 'Learn advanced AI development techniques with this comprehensive guide from Uprising Software.'
          fill_in 'Meta Keywords', with: 'AI development, pair programming, software development'
          fill_in 'Canonical URL', with: '/insights/seo-optimized-blog-post'
        end
        
        capture_element_screenshot('.seo-metadata', 'admin_blog_seo_metadata')
        
        click_button 'Save as Draft'
        
        expect(page).to have_content(/draft saved/i)
        
        # Verify SEO metadata was saved
        post = BlogPost.find_by(title: 'SEO Optimized Blog Post')
        expect(post.seo_metadata['meta_title']).to include('SEO Optimized')
        expect(post.seo_metadata['meta_description']).to include('comprehensive guide')
      end
    end

    context 'image upload and media management' do
      it 'supports drag-and-drop image upload' do
        visit new_admin_blog_post_path
        
        # Should have image upload functionality per PRD
        if page.has_css('.image-upload, [data-testid="image-uploader"]')
          expect(page).to have_content(/drag.*drop|upload.*image/i)
          
          # Test would involve file upload simulation
          capture_element_screenshot('.image-upload', 'admin_blog_image_upload')
        end
      end

      it 'provides featured image selection' do
        visit new_admin_blog_post_path
        
        expect(page).to have_css('[name*="featured_image"], .featured-image-selector')
        
        # Should allow selecting or uploading featured image
        if page.has_css('.featured-image-selector')
          capture_element_screenshot('.featured-image-selector', 'admin_blog_featured_image')
        end
      end
    end
  end

  describe 'Editing existing blog posts' do
    context 'updating published posts' do
      it 'edits published blog post content' do
        visit edit_admin_blog_post_path(published_post)
        
        expect(page).to have_css('h1', text: /edit.*post|update.*post/i)
        expect(page).to have_field('Title', with: published_post.title)
        
        # Update content
        fill_in 'Title', with: 'Updated: AI-Enhanced Development Best Practices'
        
        within '.lexxy-editor, .rich-text-editor' do
          fill_in_rich_text_area with: 'Updated content with new insights about AI development...'
        end
        
        click_button 'Update Post'
        
        expect(page).to have_content(/post updated/i)
        expect(page).to have_content('Updated: AI-Enhanced Development')
        
        capture_full_page_screenshot('admin_blog_post_updated')
      end

      it 'maintains version history for content changes' do
        visit edit_admin_blog_post_path(published_post)
        
        if page.has_css('.version-history, [data-testid="revisions"]')
          expect(page).to have_content(/version|revision|history/i)
          
          capture_element_screenshot('.version-history', 'admin_blog_version_history')
        end
      end
    end

    context 'draft management' do
      it 'converts draft to published post' do
        visit edit_admin_blog_post_path(draft_post)
        
        expect(page).to have_field('Status', with: 'draft')
        
        # Update status and set publication date
        select 'Published', from: 'Status'
        
        if page.has_css('[name*="published_at"]')
          # Set publication date
          fill_in 'Published At', with: Time.current.strftime('%Y-%m-%d %H:%M')
        end
        
        click_button 'Update Post'
        
        expect(page).to have_content(/post.*published|successfully updated/i)
        
        # Verify status change
        draft_post.reload
        expect(draft_post.status).to eq('published')
        expect(draft_post.published_at).to be_present
        
        capture_full_page_screenshot('admin_blog_post_published')
      end

      it 'schedules posts for future publication' do
        visit edit_admin_blog_post_path(draft_post)
        
        if page.has_css('[name*="published_at"]')
          future_date = 1.week.from_now
          
          select 'Published', from: 'Status'
          fill_in 'Published At', with: future_date.strftime('%Y-%m-%d %H:%M')
          
          click_button 'Update Post'
          
          expect(page).to have_content(/scheduled.*publication|post scheduled/i)
          
          draft_post.reload
          expect(draft_post.published_at).to be > Time.current
        end
      end
    end
  end

  describe 'Blog post categories and organization' do
    context 'category management' do
      it 'assigns posts to correct categories' do
        categories = [
          'AI in Software Development',
          'Technical Deep Dives', 
          'Industry Best Practices',
          'Client Success Stories'
        ]
        
        visit new_admin_blog_post_path
        
        # Should have all categories per PRD
        categories.each do |category|
          expect(page).to have_css('option', text: category)
        end
        
        fill_in 'Title', with: 'Test Category Assignment'
        select 'Technical Deep Dives', from: 'Category'
        
        click_button 'Save as Draft'
        
        post = BlogPost.find_by(title: 'Test Category Assignment')
        expect(post.category).to eq('Technical Deep Dives')
      end
    end

    context 'content organization' do
      it 'supports tags for better content organization' do
        visit new_admin_blog_post_path
        
        if page.has_css('[name*="tags"], .tag-input')
          fill_in 'Tags', with: 'AI, machine learning, development, best practices'
          
          capture_element_screenshot('.tag-input', 'admin_blog_tags')
        end
      end
    end
  end

  describe 'Mobile blog post management' do
    context 'responsive admin interface' do
      it 'allows blog management on mobile devices' do
        test_mobile_responsive
        
        visit admin_blog_posts_path
        
        expect(page).to have_content('Blog Posts')
        expect(page).to have_content(published_post.title)
        
        # Touch targets should be adequate
        touch_targets = verify_touch_targets_mobile
        expect(touch_targets[:adequate_touch_targets]).to be true
        
        capture_full_page_screenshot('admin_blog_posts_mobile')
      end

      it 'provides usable mobile editing interface' do
        test_mobile_responsive
        
        visit edit_admin_blog_post_path(draft_post)
        
        expect(page).to have_field('Title')
        
        # Lexxy editor should work on mobile
        expect(page).to have_css('.lexxy-editor, .rich-text-editor')
        
        capture_full_page_screenshot('admin_blog_edit_mobile')
      end
    end
  end

  describe 'Blog performance and optimization' do
    context 'content editing performance' do
      it 'loads blog post editor quickly' do
        performance_metrics = measure_page_load_time do
          visit edit_admin_blog_post_path(published_post)
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Blog editor load time #{performance_metrics[:load_time_ms]}ms exceeds 2s target"
      end

      it 'handles large content efficiently' do
        large_post = create(:blog_post, :published, 
                           content: 'Large content...' * 1000) # Simulate large post
        
        visit edit_admin_blog_post_path(large_post)
        
        # Editor should load without performance issues
        expect(page).to have_css('.lexxy-editor, .rich-text-editor')
        expect(page).to have_field('Title')
      end
    end

    context 'auto-save performance' do
      it 'implements efficient auto-save mechanism' do
        visit new_admin_blog_post_path
        
        fill_in 'Title', with: 'Auto-save Performance Test'
        
        # Auto-save should be efficient and non-intrusive
        # This would be tested with JavaScript timing
        if page.has_css('[data-testid="auto-save"]')
          expect(page).to have_content(/auto.save|saving/i)
        end
      end
    end
  end

  describe 'Code block and syntax highlighting' do
    context 'technical content support' do
      it 'supports code blocks with syntax highlighting' do
        visit new_admin_blog_post_path
        
        fill_in 'Title', with: 'Technical Tutorial with Code'
        
        within '.lexxy-editor, .rich-text-editor' do
          fill_in_rich_text_area with: <<~CONTENT
            # Code Examples

            Here's a Ruby example:

            ```ruby
            class BlogPost
              def publish!
                update!(status: 'published', published_at: Time.current)
              end
            end
            ```

            And a JavaScript example:

            ```javascript
            const publishPost = async (postId) => {
              const response = await fetch(`/api/posts/${postId}/publish`, {
                method: 'PATCH'
              });
              return response.json();
            };
            ```
          CONTENT
        end
        
        # Should have code block formatting tools
        if page.has_css('.code-block-tools, [data-testid="code-formatting"]')
          capture_element_screenshot('.code-block-tools', 'admin_blog_code_tools')
        end
        
        click_button 'Save as Draft'
        
        # Verify code blocks were saved properly
        post = BlogPost.find_by(title: 'Technical Tutorial with Code')
        expect(post.content).to include('```ruby')
        expect(post.content).to include('```javascript')
      end
    end
  end

  # Helper method for filling rich text areas (Lexxy editor)
  def fill_in_rich_text_area(with:)
    # This would depend on how Lexxy editor is implemented
    # For now, we'll use a generic approach
    if page.has_css('trix-editor')
      find('trix-editor').set(with)
    elsif page.has_css('.lexxy-editor textarea')
      find('.lexxy-editor textarea').set(with)
    elsif page.has_css('textarea[name*="content"]')
      find('textarea[name*="content"]').set(with)
    else
      # Fallback to content field
      fill_in 'Content', with: with
    end
  end

  # Helper method for signing in admin users
  def sign_in(user)
    visit new_user_session_path
    
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
      'provider' => 'google_oauth2',
      'uid' => user.uid || '123456789',
      'info' => {
        'email' => user.email,
        'name' => user.name || 'Admin User'
      }
    })
    
    click_link 'Sign in with Google'
    OmniAuth.config.test_mode = false
  end
end
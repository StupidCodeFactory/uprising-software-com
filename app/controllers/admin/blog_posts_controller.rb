class Admin::BlogPostsController < Admin::BaseController
  before_action :find_blog_post, only: [:show, :edit, :update, :destroy, :preview]

  def index
    Rails.logger.debug "=== ADMIN BLOG POSTS INDEX DEBUG ==="
    Rails.logger.debug "Total blog posts in database: #{BlogPost.count}"
    Rails.logger.debug "All blog posts: #{BlogPost.all.to_a.inspect}"
    
    @blog_posts = BlogPost.all
    Rails.logger.debug "After BlogPost.all: #{@blog_posts.count}"
    
    @blog_posts = @blog_posts.by_category(params[:category]) if params[:category].present?
    Rails.logger.debug "After category filter: #{@blog_posts.count}"
    
    @blog_posts = @blog_posts.where(status: params[:status]) if params[:status].present?
    Rails.logger.debug "After status filter: #{@blog_posts.count}"
    
    @blog_posts = @blog_posts.recent
    Rails.logger.debug "After recent scope: #{@blog_posts.count}"
    Rails.logger.debug "Final @blog_posts: #{@blog_posts.to_a.inspect}"
    
    @categories = BlogPost.distinct.pluck(:category).compact
    Rails.logger.debug "Categories: #{@categories.inspect}"
  end

  def show
  end

  def new
    @blog_post = BlogPost.new
  end

  def create
    @blog_post = BlogPost.new(blog_post_params)

    if @blog_post.save
      redirect_to admin_blog_post_path(@blog_post), notice: 'Blog post created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @blog_post.update(blog_post_params)
      redirect_to admin_blog_post_path(@blog_post), notice: 'Blog post updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @blog_post.destroy
    redirect_to admin_blog_posts_path, notice: 'Blog post deleted successfully.'
  end

  def preview
    # Update blog post with current form data for preview
    @blog_post.assign_attributes(blog_post_params)
    
    respond_to do |format|
      format.turbo_stream {
        render turbo_stream: turbo_stream.replace(
          'blog-post-preview',
          partial: 'admin/blog_posts/preview_content',
          locals: { blog_post: @blog_post }
        )
      }
    end
  end

  private

  def find_blog_post
    @blog_post = BlogPost.friendly.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    # Fallback to regular find if friendly find fails (useful for tests)
    @blog_post = BlogPost.find(params[:id])
  end

  def blog_post_params
    params.require(:blog_post).permit(
      :title, :content, :excerpt, :featured_image, :category, :status, :published_at,
      seo_metadata: [:title, :description, :keywords]
    )
  end
end
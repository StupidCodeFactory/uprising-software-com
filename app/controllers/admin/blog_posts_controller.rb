class Admin::BlogPostsController < Admin::BaseController
  before_action :find_blog_post, only: [:show, :edit, :update, :destroy, :preview]

  def index
    @blog_posts = BlogPost.all
    @blog_posts = @blog_posts.by_category(params[:category]) if params[:category].present?
    @blog_posts = @blog_posts.where(status: params[:status]) if params[:status].present?
    @blog_posts = @blog_posts.recent.page(params[:page])
    
    @categories = BlogPost.distinct.pluck(:category).compact
  end

  def show
  end

  def new
    @blog_post = BlogPost.new
  end

  def create
    @blog_post = BlogPost.new(blog_post_params)

    if @blog_post.save
      respond_to do |format|
        format.html { redirect_to admin_blog_post_path(@blog_post), notice: 'Blog post created successfully.' }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.redirect(admin_blog_post_path(@blog_post))
        }
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            'blog-post-form',
            partial: 'admin/blog_posts/form',
            locals: { blog_post: @blog_post }
          )
        }
      end
    end
  end

  def edit
  end

  def update
    if @blog_post.update(blog_post_params)
      respond_to do |format|
        format.html { redirect_to admin_blog_post_path(@blog_post), notice: 'Blog post updated successfully.' }
        format.json { render json: { id: @blog_post.id, status: 'success', message: 'Blog post updated successfully.' } }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.redirect(admin_blog_post_path(@blog_post))
        }
      end
    else
      respond_to do |format|
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @blog_post.errors, status: 'error' }, status: :unprocessable_entity }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            'blog-post-form',
            partial: 'admin/blog_posts/form',
            locals: { blog_post: @blog_post }
          )
        }
      end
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
  end

  def blog_post_params
    params.require(:blog_post).permit(
      :title, :content, :excerpt, :featured_image, :category, :status, :published_at,
      seo_metadata: [:title, :description, :keywords]
    )
  end
end
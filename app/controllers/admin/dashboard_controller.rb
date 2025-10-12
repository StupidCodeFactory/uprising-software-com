class Admin::DashboardController < Admin::BaseController
  def index
    # Only load dashboard data if user is authenticated
    # (The before_action will render login form if not authenticated)
    return unless user_signed_in? && current_user&.admin?
    
    # Dashboard statistics and metrics
    @blog_posts_count = BlogPost.count
    @published_posts_count = BlogPost.published.count
    @draft_posts_count = BlogPost.drafted.count
    @total_views = BlogPost.sum(:views_count)
    
    # Recent blog posts for quick access
    @recent_posts = BlogPost.recent.limit(5)
  end
end
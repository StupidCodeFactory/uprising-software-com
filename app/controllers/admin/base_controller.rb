class Admin::BaseController < ApplicationController
  before_action :ensure_admin_access!
  layout 'admin'

  private

  def ensure_admin_access!
    unless user_signed_in? && current_user&.admin?
      render_admin_login
    end
  end

  def render_admin_login
    # Create a resource for the login form (similar to Devise)
    @resource = User.new
    @resource_name = :user
    render 'admin/sessions/login', layout: 'application'
  end
end
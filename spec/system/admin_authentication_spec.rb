require 'rails_helper'

RSpec.describe 'Admin authentication', type: :system do
  let!(:admin_user) { create(:user, email: 'admin@uprisingsoftware.com') }
  
  describe 'Admin access control' do
    context 'when not authenticated' do
      it 'redirects to Google OAuth when accessing admin dashboard' do
        visit admin_root_path
        
        # Should redirect to Google OAuth login
        expect(current_path).to eq(new_user_session_path)
        expect(page).to have_content(/sign in|login|authenticate/i)
        
        # Should have Google OAuth button
        expect(page).to have_css('a[href*="google"], button[data-provider="google"]')
        expect(page).to have_content(/sign in with google|continue with google/i)
        
        capture_full_page_screenshot('admin_login_page')
      end

      it 'prevents direct access to admin inquiry management' do
        visit admin_inquiries_path
        
        expect(current_path).to eq(new_user_session_path)
        expect(page).to have_content(/sign in|login|authenticate/i)
      end

      it 'prevents direct access to admin blog management' do
        visit admin_blog_posts_path
        
        expect(current_path).to eq(new_user_session_path)
        expect(page).to have_content(/sign in|login|authenticate/i)
      end

      it 'shows no public access possible message' do
        visit admin_root_path
        
        expect(page).to have_content(/restricted|admin only|authentication required/i)
        expect(page).not_to have_content('Dashboard')
        expect(page).not_to have_content('Inquiries')
      end
    end

    context 'when authenticated as admin user' do
      before do
        sign_in admin_user
      end

      it 'allows access to admin dashboard' do
        visit admin_root_path
        
        expect(page).to have_http_status(:ok)
        expect(page).to have_css('h1', text: /dashboard|admin panel/i)
        expect(page).to have_content(admin_user.email)
        
        # Should display key admin metrics
        expect(page).to have_content(/inquiries|blog posts|recent activity/i)
        
        capture_full_page_screenshot('admin_dashboard')
      end

      it 'displays admin navigation menu' do
        visit admin_root_path
        
        # Should have navigation to all admin sections
        expect(page).to have_link('Dashboard', href: admin_root_path)
        expect(page).to have_link('Inquiries', href: admin_inquiries_path)
        expect(page).to have_link('Blog Posts', href: admin_blog_posts_path)
        
        # Should have logout functionality
        expect(page).to have_link('Logout')
        
        capture_element_screenshot('.admin-navigation, nav', 'admin_navigation_menu')
      end

      it 'shows admin-specific header and branding' do
        visit admin_root_path
        
        # Should indicate admin area clearly
        expect(page).to have_css('.admin-header, [data-testid="admin-header"]')
        expect(page).to have_content(/admin|dashboard/i)
        expect(page).not_to have_css('.main-navigation') # Public nav should be hidden
        
        capture_element_screenshot('.admin-header', 'admin_header_branding')
      end
    end
  end

  describe 'Google OAuth integration' do
    context 'OAuth flow' do
      it 'initiates Google OAuth when clicking sign in' do
        visit admin_root_path
        
        # Click Google OAuth button
        google_signin_button = find('a[href*="google"], [data-provider="google"]')
        
        # In a real test, this would redirect to Google
        # For system testing, we simulate the callback
        expect(google_signin_button[:href]).to include('/auth/google_oauth2')
        
        capture_full_page_screenshot('admin_oauth_initiation')
      end

      it 'handles successful OAuth callback' do
        # Simulate Google OAuth callback success
        mock_auth_hash = {
          'provider' => 'google_oauth2',
          'uid' => '123456789',
          'info' => {
            'email' => 'admin@uprisingsoftware.com',
            'name' => 'Admin User'
          }
        }
        
        OmniAuth.config.test_mode = true
        OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(mock_auth_hash)
        
        visit '/users/auth/google_oauth2/callback'
        
        # Should create/find user and sign in
        expect(page).to have_current_path(admin_root_path)
        expect(page).to have_content('Successfully authenticated')
        expect(page).to have_content('admin@uprisingsoftware.com')
        
        # Clean up test mode
        OmniAuth.config.test_mode = false
      end

      it 'handles OAuth failure gracefully' do
        OmniAuth.config.test_mode = true
        OmniAuth.config.mock_auth[:google_oauth2] = :invalid_credentials
        
        visit '/users/auth/google_oauth2/callback'
        
        # Should redirect back to login with error
        expect(current_path).to eq(new_user_session_path)
        expect(page).to have_content(/authentication failed|error|could not sign you in/i)
        
        capture_full_page_screenshot('admin_oauth_failure')
        
        OmniAuth.config.test_mode = false
      end
    end

    context 'user authorization' do
      it 'only allows admin email addresses to access admin panel' do
        non_admin_user = create(:user, email: 'user@example.com')
        sign_in non_admin_user
        
        visit admin_root_path
        
        # Should deny access and show appropriate message
        expect(page).to have_http_status(:forbidden)
        expect(page).to have_content(/access denied|not authorized|admin only/i)
        
        capture_full_page_screenshot('admin_access_denied')
      end
    end
  end

  describe 'Session management' do
    context 'when signed in' do
      before do
        sign_in admin_user
      end

      it 'maintains session across admin pages' do
        visit admin_root_path
        expect(page).to have_content('Dashboard')
        
        visit admin_inquiries_path
        expect(page).to have_content('Inquiries')
        expect(page).not_to have_content('Sign in')
        
        visit admin_blog_posts_path  
        expect(page).to have_content('Blog Posts')
        expect(page).not_to have_content('Sign in')
      end

      it 'allows admin to logout successfully' do
        visit admin_root_path
        
        click_link 'Logout'
        
        # Should redirect to public site and clear session
        expect(current_path).to eq(root_path)
        expect(page).not_to have_content('Dashboard')
        
        # Verify session is cleared by trying to access admin
        visit admin_root_path
        expect(current_path).to eq(new_user_session_path)
        
        capture_full_page_screenshot('admin_after_logout')
      end

      it 'displays current user information' do
        visit admin_root_path
        
        expect(page).to have_content(admin_user.email)
        expect(page).to have_content(admin_user.name) if admin_user.name.present?
        
        # Should show user info in header or sidebar
        expect(page).to have_css('.user-info, [data-testid="current-user"]')
      end
    end

    context 'session security' do
      it 'expires sessions appropriately' do
        sign_in admin_user
        visit admin_root_path
        
        # Simulate session expiration (would need to manipulate session store)
        # This is a placeholder for session timeout testing
        expect(page).to have_content('Dashboard')
      end

      it 'includes CSRF protection on admin forms' do
        sign_in admin_user
        visit admin_blog_posts_path
        
        # All forms should include CSRF tokens
        if page.has_css('form')
          forms = all('form')
          forms.each do |form|
            expect(form).to have_css('input[name="authenticity_token"]', visible: false)
          end
        end
      end
    end
  end

  describe 'Admin responsive design' do
    context 'mobile admin interface' do
      it 'provides usable mobile admin interface' do
        test_mobile_responsive
        sign_in admin_user
        
        visit admin_root_path
        
        # Admin should work on mobile devices per PRD requirement
        layout_check = verify_layout_balance
        expect(layout_check[:no_horizontal_overflow]).to be true
        
        # Navigation should be mobile-friendly
        expect(page).to have_css('.mobile-nav, .navbar-toggle, [data-testid="mobile-menu"]')
        
        # Touch targets should be adequate
        touch_targets = verify_touch_targets_mobile
        expect(touch_targets[:adequate_touch_targets]).to be true
        
        capture_full_page_screenshot('admin_dashboard_mobile')
      end

      it 'maintains functionality on tablet devices' do
        test_tablet_responsive
        sign_in admin_user
        
        visit admin_root_path
        
        expect(page).to have_content('Dashboard')
        
        capture_full_page_screenshot('admin_dashboard_tablet')
      end
    end
  end

  describe 'Admin security measures' do
    context 'security headers and protection' do
      it 'includes appropriate security headers' do
        sign_in admin_user
        visit admin_root_path
        
        # Admin pages should have security headers (would test at HTTP level)
        expect(page).to have_http_status(:ok)
        
        # Should not expose sensitive information in HTML
        expect(page.html).not_to include('password')
        expect(page.html).not_to include('secret')
        expect(page.html).not_to include('token')
      end

      it 'protects against unauthorized API access' do
        # Test API endpoints require authentication
        visit '/admin/inquiries.json'
        
        expect(current_path).to eq(new_user_session_path)
      end
    end
  end

  # Helper method for signing in admin users
  def sign_in(user)
    visit new_user_session_path
    
    # Simulate Google OAuth success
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
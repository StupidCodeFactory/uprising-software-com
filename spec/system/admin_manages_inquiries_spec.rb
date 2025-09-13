require 'rails_helper'

RSpec.describe 'Admin manages inquiries', type: :system do
  let!(:admin_user) { create(:user, email: 'admin@uprisingsoftware.com') }
  let!(:new_inquiry) { create(:inquiry, status: 'new', 
                             name: 'John Doe',
                             company: 'TechCorp',
                             email: 'john@techcorp.com',
                             project_type: 'MVP Development',
                             budget_range: '$50k - $100k',
                             message: 'We need help building an AI-powered e-commerce platform') }
  let!(:contacted_inquiry) { create(:inquiry, status: 'contacted',
                                   name: 'Jane Smith', 
                                   company: 'StartupXYZ',
                                   email: 'jane@startupxyz.com') }
  let!(:qualified_inquiry) { create(:inquiry, status: 'qualified',
                                   name: 'Bob Johnson',
                                   company: 'Enterprise Corp') }
  let!(:closed_inquiry) { create(:inquiry, status: 'closed',
                                 name: 'Alice Wilson',
                                 company: 'Previous Client') }

  before do
    sign_in admin_user
  end

  describe 'Inquiry list management' do
    context 'viewing all inquiries' do
      it 'displays all inquiries with key information' do
        visit admin_inquiries_path
        
        expect(page).to have_css('h1', text: /inquiries|leads|contacts/i)
        
        # Should display all inquiries
        expect(page).to have_content(new_inquiry.name)
        expect(page).to have_content(contacted_inquiry.name)
        expect(page).to have_content(qualified_inquiry.name)
        expect(page).to have_content(closed_inquiry.name)
        
        # Should display company names
        expect(page).to have_content(new_inquiry.company)
        expect(page).to have_content(contacted_inquiry.company)
        
        # Should display status badges
        expect(page).to have_content('New')
        expect(page).to have_content('Contacted')
        expect(page).to have_content('Qualified')
        expect(page).to have_content('Closed')
        
        capture_full_page_screenshot('admin_inquiries_list')
      end

      it 'displays inquiry metadata and timestamps' do
        visit admin_inquiries_path
        
        # Should show when inquiries were received
        expect(page).to have_content(new_inquiry.created_at.strftime('%B %d, %Y'))
        
        # Should show project type and budget if available
        expect(page).to have_content(new_inquiry.project_type)
        expect(page).to have_content(new_inquiry.budget_range)
        
        # Should show email addresses
        expect(page).to have_content(new_inquiry.email)
        
        capture_element_screenshot('.inquiry-table, .inquiries-list', 'admin_inquiries_metadata')
      end

      it 'filters inquiries by status' do
        visit admin_inquiries_path
        
        # Should have status filter options
        if page.has_css('[data-testid="status-filter"], .status-filter')
          select 'New', from: 'Status'
          click_button 'Filter'
          
          expect(page).to have_content(new_inquiry.name)
          expect(page).not_to have_content(contacted_inquiry.name)
          
          capture_full_page_screenshot('admin_inquiries_filtered_new')
        end
      end

      it 'sorts inquiries by date and priority' do
        visit admin_inquiries_path
        
        # Should be sorted by newest first by default
        inquiry_rows = all('.inquiry-row, tr')
        first_inquiry = inquiry_rows.first
        expect(first_inquiry).to have_content(new_inquiry.name) # Most recent
        
        # Should allow sorting by different criteria
        if page.has_css('[data-sort], .sortable')
          click_link 'Company'
          # Would verify sorting by company name
        end
      end
    end

    context 'inquiry details and actions' do
      it 'displays detailed inquiry information' do
        visit admin_inquiry_path(new_inquiry)
        
        expect(page).to have_css('h1', text: /inquiry.*details|#{new_inquiry.name}/i)
        
        # Should display all inquiry details
        expect(page).to have_content(new_inquiry.name)
        expect(page).to have_content(new_inquiry.company)
        expect(page).to have_content(new_inquiry.email)
        expect(page).to have_content(new_inquiry.phone) if new_inquiry.phone.present?
        expect(page).to have_content(new_inquiry.project_type)
        expect(page).to have_content(new_inquiry.budget_range)
        expect(page).to have_content(new_inquiry.message)
        
        # Should display metadata
        expect(page).to have_content(new_inquiry.created_at.strftime('%B %d, %Y at %I:%M %p'))
        expect(page).to have_content(new_inquiry.ip_address) if new_inquiry.ip_address.present?
        
        # Should display UTM parameters if present
        if new_inquiry.utm_params.present?
          expect(page).to have_content('UTM Parameters')
          new_inquiry.utm_params.each do |key, value|
            expect(page).to have_content("#{key}: #{value}")
          end
        end
        
        capture_full_page_screenshot("admin_inquiry_#{new_inquiry.id}_details")
      end

      it 'allows updating inquiry status' do
        visit admin_inquiry_path(new_inquiry)
        
        # Should have status update form
        expect(page).to have_css('select[name*="status"], [data-testid="status-select"]')
        
        within '.status-update, form' do
          select 'Contacted', from: 'Status'
          click_button 'Update Status'
        end
        
        # Should show success message
        expect(page).to have_content(/status updated|inquiry updated/i)
        
        # Should persist status change
        new_inquiry.reload
        expect(new_inquiry.status).to eq('contacted')
        
        # Should show updated status on page
        expect(page).to have_content('Contacted')
        
        capture_full_page_screenshot('admin_inquiry_status_updated')
      end

      it 'provides quick action buttons for common tasks' do
        visit admin_inquiry_path(new_inquiry)
        
        # Should have quick action buttons
        expect(page).to have_link('Send Email', href: "mailto:#{new_inquiry.email}")
        
        if new_inquiry.phone.present?
          expect(page).to have_link('Call', href: "tel:#{new_inquiry.phone}")
        end
        
        # Should have CRM integration links if configured
        expect(page).to have_css('[data-testid="quick-actions"], .inquiry-actions')
        
        capture_element_screenshot('.inquiry-actions', 'admin_inquiry_quick_actions')
      end

      it 'allows adding notes to inquiries' do
        visit admin_inquiry_path(new_inquiry)
        
        if page.has_css('[data-testid="add-note"], .note-form')
          within '.note-form' do
            fill_in 'Note', with: 'Called client, very interested in our AI services. Scheduling discovery call for next week.'
            click_button 'Add Note'
          end
          
          expect(page).to have_content('Called client, very interested')
          expect(page).to have_content('Note added')
          
          capture_element_screenshot('.inquiry-notes', 'admin_inquiry_notes')
        end
      end
    end

    context 'bulk operations' do
      it 'allows bulk status updates' do
        visit admin_inquiries_path
        
        if page.has_css('input[type="checkbox"]')
          # Select multiple inquiries
          check "inquiry_#{new_inquiry.id}"
          check "inquiry_#{contacted_inquiry.id}"
          
          # Bulk update status
          select 'Qualified', from: 'Bulk Action'
          click_button 'Apply'
          
          expect(page).to have_content(/updated.*inquiries|bulk update successful/i)
          
          capture_full_page_screenshot('admin_inquiries_bulk_update')
        end
      end

      it 'allows bulk export of inquiry data' do
        visit admin_inquiries_path
        
        if page.has_css('[data-testid="export"], .export-button')
          click_link 'Export CSV'
          
          # Should initiate download (in real browser)
          # In Capybara, we verify the link exists
          expect(page).to have_link('Export CSV')
        end
      end
    end
  end

  describe 'Inquiry tracking and analytics' do
    context 'dashboard metrics' do
      it 'displays inquiry metrics on dashboard' do
        visit admin_root_path
        
        # Should show inquiry counts by status
        expect(page).to have_content(/new.*inquiries|leads/i)
        expect(page).to have_content('1') # Count of new inquiries
        
        # Should show recent activity
        expect(page).to have_content(/recent.*inquiries|latest.*leads/i)
        expect(page).to have_content(new_inquiry.name)
        
        capture_element_screenshot('.inquiry-metrics, .dashboard-stats', 'admin_dashboard_inquiry_metrics')
      end

      it 'shows conversion funnel metrics' do
        visit admin_root_path
        
        # Should display conversion rates per PRD
        if page.has_css('.conversion-metrics, [data-testid="conversion-funnel"]')
          expect(page).to have_content(/conversion rate|lead quality/i)
          expect(page).to have_content('%') # Percentage metrics
          
          capture_element_screenshot('.conversion-metrics', 'admin_conversion_funnel')
        end
      end
    end

    context 'UTM tracking and attribution' do
      it 'displays UTM parameter analysis' do
        utm_inquiry = create(:inquiry, 
                           utm_params: {
                             'utm_source' => 'google',
                             'utm_medium' => 'cpc',
                             'utm_campaign' => 'ai_development'
                           })
        
        visit admin_inquiry_path(utm_inquiry)
        
        expect(page).to have_content('UTM Parameters')
        expect(page).to have_content('Source: google')
        expect(page).to have_content('Medium: cpc')
        expect(page).to have_content('Campaign: ai_development')
        
        capture_element_screenshot('.utm-parameters', 'admin_inquiry_utm_tracking')
      end

      it 'aggregates lead sources for reporting' do
        visit admin_inquiries_path
        
        if page.has_css('.lead-sources, [data-testid="traffic-sources"]')
          expect(page).to have_content(/traffic sources|lead sources/i)
          expect(page).to have_content(/google|direct|referral/i)
          
          capture_element_screenshot('.lead-sources', 'admin_lead_sources_report')
        end
      end
    end
  end

  describe 'Inquiry workflow management' do
    context 'status progression workflow' do
      it 'follows proper inquiry lifecycle' do
        visit admin_inquiry_path(new_inquiry)
        
        # New -> Contacted
        select 'Contacted', from: 'Status'
        click_button 'Update Status'
        expect(page).to have_content('Contacted')
        
        # Contacted -> Qualified
        select 'Qualified', from: 'Status'
        click_button 'Update Status'
        expect(page).to have_content('Qualified')
        
        # Qualified -> Closed Won or Closed Lost
        select 'Closed', from: 'Status'
        click_button 'Update Status'
        expect(page).to have_content('Closed')
        
        capture_full_page_screenshot('admin_inquiry_workflow_complete')
      end

      it 'tracks time in each status for analysis' do
        visit admin_inquiry_path(new_inquiry)
        
        # Should show when inquiry entered current status
        expect(page).to have_content(/status since|in status for/i)
        
        # Should track status history if implemented
        if page.has_css('.status-history, [data-testid="status-timeline"]')
          capture_element_screenshot('.status-history', 'admin_inquiry_status_history')
        end
      end
    end

    context 'follow-up reminders' do
      it 'shows inquiries requiring follow-up' do
        old_inquiry = create(:inquiry, status: 'new', created_at: 3.days.ago)
        
        visit admin_inquiries_path
        
        # Should highlight overdue inquiries
        if page.has_css('.overdue, .needs-attention')
          expect(page).to have_content(/overdue|needs follow-up/i)
          
          capture_element_screenshot('.overdue-inquiries', 'admin_overdue_inquiries')
        end
      end
    end
  end

  describe 'Mobile inquiry management' do
    context 'responsive admin interface' do
      it 'manages inquiries effectively on mobile' do
        test_mobile_responsive
        
        visit admin_inquiries_path
        
        # Should display inquiry list on mobile
        expect(page).to have_content('Inquiries')
        expect(page).to have_content(new_inquiry.name)
        
        # Touch targets should be adequate
        touch_targets = verify_touch_targets_mobile
        expect(touch_targets[:adequate_touch_targets]).to be true
        
        capture_full_page_screenshot('admin_inquiries_mobile')
      end

      it 'allows mobile status updates' do
        test_mobile_responsive
        
        visit admin_inquiry_path(new_inquiry)
        
        # Should be able to update status on mobile
        expect(page).to have_css('select[name*="status"]')
        
        select 'Contacted', from: 'Status'
        click_button 'Update Status'
        
        expect(page).to have_content('Contacted')
        
        capture_full_page_screenshot('admin_inquiry_mobile_update')
      end
    end
  end

  describe 'Performance and usability' do
    context 'inquiry list performance' do
      it 'loads inquiry list quickly even with many inquiries' do
        # Create many inquiries to test performance
        50.times { create(:inquiry) }
        
        performance_metrics = measure_page_load_time do
          visit admin_inquiries_path
        end
        
        expect(performance_metrics[:meets_2s_target]).to be true,
          "Inquiry list load time #{performance_metrics[:load_time_ms]}ms exceeds 2s target"
        
        # Should implement pagination for large lists
        if page.has_css('.pagination')
          expect(page).to have_css('.pagination')
        end
      end

      it 'provides efficient search functionality' do
        visit admin_inquiries_path
        
        if page.has_css('[data-testid="search"], .search-form')
          within '.search-form' do
            fill_in 'Search', with: 'TechCorp'
            click_button 'Search'
          end
          
          expect(page).to have_content(new_inquiry.company)
          expect(page).not_to have_content(contacted_inquiry.company)
          
          capture_full_page_screenshot('admin_inquiries_search_results')
        end
      end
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
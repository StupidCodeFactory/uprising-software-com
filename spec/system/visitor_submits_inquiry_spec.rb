require 'rails_helper'

RSpec.describe 'Visitor submits inquiry', type: :system do
  describe 'Contact form functionality' do
    context 'valid inquiry submission' do
      it 'successfully submits inquiry with all required fields' do
        visit contact_path
        
        expect(page).to have_css('h1', text: /Contact|Get in Touch|Let\'s Talk/)
        expect(page).to have_css('form[action="/inquiries"]')
        
        # Capture initial contact form
        capture_full_page_screenshot('contact_form_initial')
        
        # Fill out form with valid data
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'John Doe'
          fill_in 'Company', with: 'TechCorp Inc'
          fill_in 'Email', with: 'john.doe@techcorp.com'
          fill_in 'Phone', with: '+1-555-123-4567'
          select 'MVP Development', from: 'Project Type'
          select '$50k - $100k', from: 'Budget Range'
          fill_in 'Message', with: 'We need to build a new e-commerce platform with AI recommendations. Looking for a technical partner who can deliver quickly.'
          
          # Capture filled form
          capture_full_page_screenshot('contact_form_filled')
          
          click_button 'Send Message'
        end
        
        # Should show loading state during submission
        expect(page).to have_content(/sending|processing/i, wait: 1)
        
        # Should redirect to success page or show success message
        expect(page).to have_content(/thank you|message sent|we.*ll be in touch/i)
        expect(current_path).to eq(contact_path)
        
        # Capture success state
        capture_full_page_screenshot('contact_form_success')
        
        # Verify inquiry was created in database
        inquiry = Inquiry.last
        expect(inquiry).to be_present
        expect(inquiry.name).to eq('John Doe')
        expect(inquiry.company).to eq('TechCorp Inc')
        expect(inquiry.email).to eq('john.doe@techcorp.com')
        expect(inquiry.phone).to eq('+1-555-123-4567')
        expect(inquiry.project_type).to eq('MVP Development')
        expect(inquiry.budget_range).to eq('$50k - $100k')
        expect(inquiry.message).to include('e-commerce platform')
        expect(inquiry.status).to eq('new')
        expect(inquiry.ip_address).to be_present
      end

      it 'captures UTM parameters from query string' do
        utm_params = {
          utm_source: 'google',
          utm_medium: 'cpc', 
          utm_campaign: 'ai_development',
          utm_term: 'ai+software+development',
          utm_content: 'landing_page_cta'
        }
        
        visit contact_path(**utm_params)
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Jane Smith'
          fill_in 'Email', with: 'jane@startup.com'
          fill_in 'Message', with: 'Interested in your AI development services.'
          
          click_button 'Send Message'
        end
        
        # Verify UTM parameters were captured
        inquiry = Inquiry.last
        expect(inquiry.utm_params).to include(
          'utm_source' => 'google',
          'utm_medium' => 'cpc',
          'utm_campaign' => 'ai_development'
        )
      end

      it 'sends email notification to admin' do
        ActionMailer::Base.deliveries.clear
        
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Test User'
          fill_in 'Email', with: 'test@example.com'
          fill_in 'Message', with: 'Test inquiry message'
          
          click_button 'Send Message'
        end
        
        # Verify email was sent
        expect(ActionMailer::Base.deliveries.count).to eq(1)
        
        email = ActionMailer::Base.deliveries.last
        expect(email.to).to include('admin@uprisingsoftware.com')
        expect(email.subject).to include('New Inquiry')
        expect(email.body.to_s).to include('Test User')
        expect(email.body.to_s).to include('test@example.com')
      end
    end

    context 'form validation' do
      it 'validates required fields' do
        visit contact_path
        
        # Try to submit empty form
        within 'form[action="/inquiries"]' do
          click_button 'Send Message'
        end
        
        # Should show validation errors
        expect(page).to have_content(/name.*required|please fill.*name/i)
        expect(page).to have_content(/email.*required|please fill.*email/i)
        expect(page).to have_content(/message.*required|please fill.*message/i)
        
        # Capture validation errors
        capture_full_page_screenshot('contact_form_validation_errors')
        
        # Form should still be present for correction
        expect(page).to have_css('form[action="/inquiries"]')
      end

      it 'validates email format' do
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Test User'
          fill_in 'Email', with: 'invalid-email'
          fill_in 'Message', with: 'Test message'
          
          click_button 'Send Message'
        end
        
        expect(page).to have_content(/email.*invalid|please enter.*valid email/i)
      end

      it 'validates message length' do
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Test User'
          fill_in 'Email', with: 'test@example.com'
          fill_in 'Message', with: 'Hi' # Too short
          
          click_button 'Send Message'
        end
        
        expect(page).to have_content(/message.*too short|please provide.*details/i)
      end
    end

    context 'spam protection and rate limiting' do
      it 'includes reCAPTCHA for spam protection' do
        visit contact_path
        
        # Should include reCAPTCHA widget
        expect(page).to have_css('.g-recaptcha, [data-sitekey]')
      end

      it 'rate limits form submissions per IP' do
        # Submit maximum allowed submissions (5 per hour per PRD)
        6.times do |i|
          visit contact_path
          
          within 'form[action="/inquiries"]' do
            fill_in 'Name', with: "Test User #{i}"
            fill_in 'Email', with: "test#{i}@example.com"
            fill_in 'Message', with: "Test message #{i}"
            
            click_button 'Send Message'
          end
          
          if i < 5
            expect(page).to have_content(/thank you|message sent/i)
          else
            # 6th submission should be rate limited
            expect(page).to have_content(/rate limit|too many requests|try again later/i)
          end
        end
        
        capture_full_page_screenshot('contact_form_rate_limited')
      end
    end

    context 'user experience during submission' do
      it 'shows loading state during form submission' do
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Test User'
          fill_in 'Email', with: 'test@example.com'
          fill_in 'Message', with: 'Test message'
          
          # Submit form and immediately check for loading state
          click_button 'Send Message'
          
          # Should show loading state briefly
          expect(page).to have_css('.loading, [data-loading], .spinner', wait: 0.5)
        end
      end

      it 'disables form during submission to prevent double-submit' do
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Test User'
          fill_in 'Email', with: 'test@example.com'
          fill_in 'Message', with: 'Test message'
          
          submit_button = find('input[type="submit"], button[type="submit"]')
          
          # Submit form
          submit_button.click
          
          # Button should be disabled during submission
          expect(submit_button).to be_disabled
        end
      end
    end

    context 'form accessibility' do
      it 'includes proper labels and ARIA attributes' do
        visit contact_path
        
        # All form fields should have labels
        form_fields = all('input[type="text"], input[type="email"], textarea, select')
        form_fields.each do |field|
          field_id = field[:id]
          expect(page).to have_css("label[for='#{field_id}']"), 
            "Field #{field_id} should have a corresponding label"
        end
        
        # Form should have proper ARIA attributes
        expect(page).to have_css('form[role="form"], form[aria-label]')
        
        # Required fields should be marked
        expect(page).to have_css('input[required], textarea[required]')
        expect(page).to have_css('[aria-required="true"]')
      end

      it 'provides clear error messaging' do
        visit contact_path
        
        within 'form[action="/inquiries"]' do
          click_button 'Send Message'
        end
        
        # Error messages should be associated with fields
        expect(page).to have_css('[aria-invalid="true"]')
        expect(page).to have_css('[role="alert"], .error-message')
      end
    end
  end

  describe 'Contact page content and design' do
    it 'displays compelling contact page content' do
      visit contact_path
      
      # Should include key messaging per PRD
      expect(page).to have_content(/let.*s build something amazing|ready to get started|start your project/i)
      expect(page).to have_content(/AI-enhanced|3x faster|production-ready/i)
      
      # Should include contact information
      expect(page).to have_content(/email|phone|office/i)
      
      # Should include clear value proposition
      expect(page).to have_content(/consultation|discovery call|project timeline/i)
      
      capture_full_page_screenshot('contact_page_content')
    end

    it 'includes social proof elements' do
      visit contact_path
      
      # Should display client logos or testimonials
      expect(page).to have_css('[data-testid="client-logos"], .testimonials, .social-proof')
      
      # Should include credibility indicators
      expect(page).to have_content(/trusted by|worked with|clients include/i)
      
      capture_element_screenshot('.social-proof, [data-testid="social-proof"]', 'contact_social_proof')
    end

    it 'provides alternative contact methods' do
      visit contact_path
      
      # Should offer multiple ways to get in touch
      expect(page).to have_content(/email.*uprisingsoftware\.com/)
      expect(page).to have_content(/schedule.*call|book.*consultation/)
      
      # May include calendar booking widget
      if page.has_css('[data-testid="calendar-widget"]')
        capture_element_screenshot('[data-testid="calendar-widget"]', 'contact_calendar_widget')
      end
    end
  end

  describe 'Mobile contact form experience' do
    it 'provides optimal mobile form experience' do
      test_mobile_responsive
      
      visit contact_path
      
      # Verify mobile-optimized layout
      layout_check = verify_layout_balance
      expect(layout_check[:no_horizontal_overflow]).to be true
      
      # Verify touch targets are adequate
      touch_targets = verify_touch_targets_mobile
      expect(touch_targets[:adequate_touch_targets]).to be true, 
        'All buttons should be at least 44px for touch targets'
      
      # Form should be easy to use on mobile
      expect(page).to have_css('input[type="email"]') # Should trigger email keyboard
      expect(page).to have_css('input[type="tel"], input[pattern*="[0-9]"]') # Should trigger number keyboard
      
      capture_full_page_screenshot('contact_form_mobile')
      
      # Test form submission on mobile
      within 'form[action="/inquiries"]' do
        fill_in 'Name', with: 'Mobile User'
        fill_in 'Email', with: 'mobile@example.com'
        fill_in 'Message', with: 'Testing mobile form submission'
        
        click_button 'Send Message'
      end
      
      expect(page).to have_content(/thank you|message sent/i)
      capture_full_page_screenshot('contact_form_mobile_success')
    end
  end

  describe 'Performance requirements' do
    it 'loads contact form quickly' do
      performance_metrics = measure_page_load_time do
        visit contact_path
      end
      
      expect(performance_metrics[:meets_2s_target]).to be true,
        "Contact page load time #{performance_metrics[:load_time_ms]}ms exceeds 2s target"
      
      # Form should be immediately interactive
      expect(page).to have_css('input[name="inquiry[name]"]:enabled')
    end

    it 'submits form quickly' do
      visit contact_path
      
      submission_time = measure_page_load_time do
        within 'form[action="/inquiries"]' do
          fill_in 'Name', with: 'Speed Test'
          fill_in 'Email', with: 'speed@example.com'
          fill_in 'Message', with: 'Testing form submission speed'
          
          click_button 'Send Message'
        end
        
        expect(page).to have_content(/thank you|message sent/i)
      end
      
      # Form submission should be under 500ms per PRD
      expect(submission_time[:load_time_ms]).to be < 500,
        "Form submission took #{submission_time[:load_time_ms]}ms, should be under 500ms"
    end
  end
end
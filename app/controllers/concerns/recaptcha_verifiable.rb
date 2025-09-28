module RecaptchaVerifiable
  extend ActiveSupport::Concern

  private

  def verify_recaptcha_v3(response_token:, action: 'submit', minimum_score: 0.5)
    # Skip verification in development and test environments
    return true if Rails.env.development? || Rails.env.test?
    
    # Skip if no response provided
    return false if response_token.blank?

    begin
      # Verify with Google's reCAPTCHA API
      response = verify_recaptcha_token(response_token)
      
      # Check if verification was successful
      unless response['success']
        Rails.logger.warn "reCAPTCHA verification failed: #{response['error-codes']}"
        return false
      end

      Rails.logger.info "reCAPTCHA verification successful"
      true
    rescue => e
      Rails.logger.error "reCAPTCHA verification error: #{e.message}"
      # Allow submission if reCAPTCHA service is down
      true
    end
  end

  def verify_recaptcha_token(token)
    uri = URI('https://www.google.com/recaptcha/api/siteverify')
    response = Net::HTTP.post_form(uri, {
      'secret' => Recaptcha.configuration.secret_key,
      'response' => token,
      'remoteip' => request.remote_ip
    })
    
    JSON.parse(response.body)
  end
end
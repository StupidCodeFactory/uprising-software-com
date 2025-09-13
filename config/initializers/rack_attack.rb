# frozen_string_literal: true

class Rack::Attack
  # Configure Cache
  # If you don't want to use Rails.cache (Rack::Attack's default), then
  # configure it here.
  #
  # Note: The store is only used for throttling (not blocklisting and
  # allowlisting). It must implement .increment and .write like
  # ActiveSupport::Cache::Store

  Rack::Attack.cache.store = Rails.cache if Rails.cache

  # Allow all local traffic
  Rack::Attack.safelist('allow-localhost') do |req|
    '127.0.0.1' == req.ip || '::1' == req.ip
  end

  # Allow all local network traffic (for development)
  Rack::Attack.safelist('allow-local-network') do |req|
    if Rails.env.development?
      req.ip.match(/\A(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[0-1])\.)/)
    end
  end

  ### Configure Throttles ###

  # Throttle requests to contact form by IP (5 requests per hour)
  Rack::Attack.throttle('inquiries/ip', limit: 5, period: 1.hour) do |req|
    if req.path == '/inquiries' && req.post?
      req.ip
    end
  end

  # Throttle requests to newsletter subscription by IP (10 requests per hour)
  Rack::Attack.throttle('newsletter/ip', limit: 10, period: 1.hour) do |req|
    if req.path == '/newsletter_subscribers' && req.post?
      req.ip
    end
  end

  # Throttle login attempts by IP (5 requests per 20 minutes)
  Rack::Attack.throttle('logins/ip', limit: 5, period: 20.minutes) do |req|
    if req.path == '/users/sign_in' && req.post?
      req.ip
    end
  end

  # Throttle login attempts by email (5 requests per 20 minutes)
  Rack::Attack.throttle('logins/email', limit: 5, period: 20.minutes) do |req|
    if req.path == '/users/sign_in' && req.post?
      # Normalize the email, using the same logic as your authentication:
      req.params['user']['email'].to_s.downcase.gsub(/\s+/, "") if req.params['user']
    end
  end

  # Generic request throttle (60 requests per minute per IP)
  Rack::Attack.throttle('req/ip', limit: 60, period: 1.minute) do |req|
    req.ip
  end

  ### Custom Throttle Response ###
  self.throttled_responder = lambda do |req|
    match_data = req.env['rack.attack.match_data']
    now = match_data[:epoch_time]

    headers = {
      'RateLimit-Limit' => match_data[:limit].to_s,
      'RateLimit-Remaining' => '0',
      'RateLimit-Reset' => (now + (match_data[:period] - (now % match_data[:period]))).to_s,
      'Content-Type' => 'application/json'
    }

    [429, headers, [{ error: "Rate limit exceeded. Try again in #{match_data[:period]} seconds." }.to_json]]
  end

  ### Logging ###
  # Log blocked requests
  ActiveSupport::Notifications.subscribe('throttle.rack_attack') do |_name, _start, _finish, _request_id, payload|
    req = payload[:request]
    Rails.logger.warn "[Rack::Attack][Throttled] #{req.ip} #{req.request_method} #{req.fullpath}"
  end
end
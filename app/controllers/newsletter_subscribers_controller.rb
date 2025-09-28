class NewsletterSubscribersController < ApplicationController
  include RecaptchaVerifiable
  
  before_action :store_utm_params, only: [:create]

  def create
    @subscriber = NewsletterSubscriber.new(subscriber_params)
    @subscriber.utm_params = current_utm_params

    recaptcha_valid = verify_recaptcha_v3(
      response_token: params['g-recaptcha-response'],
      action: 'submit',
      minimum_score: 0.3
    )

    if recaptcha_valid && @subscriber.save
      respond_to do |format|
        format.html { redirect_back(fallback_location: root_path, notice: 'Successfully subscribed to newsletter!') }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            'newsletter-form', 
            partial: 'newsletter_subscribers/success'
          )
        }
      end
    else
      respond_to do |format|
        format.html { redirect_back(fallback_location: root_path, alert: 'Unable to subscribe. Please check your email address.') }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            'newsletter-form', 
            partial: 'newsletter_subscribers/form', 
            locals: { subscriber: @subscriber }
          )
        }
      end
    end
  end

  def unsubscribe
    @subscriber = NewsletterSubscriber.find_by(email: params[:email])
    if @subscriber&.unsubscribe!
      render :unsubscribe_success
    else
      render :unsubscribe_error
    end
  end

  private

  def subscriber_params
    params.require(:newsletter_subscriber).permit(:email)
  end
end
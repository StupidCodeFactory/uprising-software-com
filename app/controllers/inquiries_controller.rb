class InquiriesController < ApplicationController
  include MetaTaggable
  include RecaptchaVerifiable
  
  before_action :store_utm_params, only: [:new, :create]

  def new
    @inquiry = Inquiry.new
    
    set_meta_tags_for_page(
      title: 'Contact Us | Start Your AI-Enhanced Development Project',
      description: 'Get in touch with Uprising Software for AI-enhanced software development services. Free consultation on Rails consulting, MVP development, and technical architecture. Contact us today.',
      keywords: [
        'contact software consultancy',
        'AI development consultation',
        'Rails consulting quote',
        'MVP development inquiry',
        'technical architecture consultation',
        'software development contact',
        'startup technical advice',
        'free development consultation'
      ]
    )
    
    # Set breadcrumbs
    breadcrumbs = [
      { name: 'Home', url: root_url },
      { name: 'Contact', url: contact_url }
    ]
    set_structured_data(:breadcrumbs, breadcrumbs)
  end

  def create
    @inquiry = Inquiry.new(inquiry_params)
    @inquiry.utm_params = current_utm_params
    @inquiry.ip_address = request.remote_ip

    recaptcha_valid = verify_recaptcha_v3(
      response_token: params['g-recaptcha-response'],
      action: 'submit',
      minimum_score: 0.5
    )

    if recaptcha_valid && @inquiry.save
      InquiryMailer.new_inquiry(@inquiry).deliver_now
      InquiryMailer.confirmation(@inquiry).deliver_now
      
      respond_to do |format|
        format.html { redirect_to contact_path, notice: 'Thank you for your inquiry! We\'ll be in touch within 24 hours.' }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            'inquiry-form', 
            partial: 'inquiries/success'
          )
        }
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            'inquiry-form', 
            partial: 'inquiries/form', 
            locals: { inquiry: @inquiry }
          )
        }
      end
    end
  end

  def contact
    redirect_to new_inquiry_path
  end

  private

  def inquiry_params
    params.require(:inquiry).permit(:name, :company, :email, :phone, :project_type, :budget_range, :message)
  end
end
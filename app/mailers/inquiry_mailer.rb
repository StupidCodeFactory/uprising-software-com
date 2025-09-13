class InquiryMailer < ApplicationMailer
  default from: ENV.fetch('MAILER_FROM_EMAIL', 'no-reply@uprisingsoftware.com')

  def new_inquiry(inquiry)
    @inquiry = inquiry
    mail(
      to: ENV.fetch('ADMIN_EMAIL', 'admin@uprisingsoftware.com'),
      subject: "New inquiry from #{@inquiry.name} (#{@inquiry.company})"
    )
  end

  def confirmation(inquiry)
    @inquiry = inquiry
    mail(
      to: @inquiry.email,
      subject: 'Thank you for your inquiry - Uprising Software'
    )
  end
end
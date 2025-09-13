class NewsletterSubscriber < ApplicationRecord
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :status, inclusion: { in: ['active', 'unsubscribed'] }

  scope :active, -> { where(status: 'active') }
  scope :unsubscribed, -> { where(status: 'unsubscribed') }
  scope :recent, -> { order(created_at: :desc) }

  before_validation :set_default_status, on: :create
  before_save :downcase_email

  def active?
    status == 'active'
  end

  def unsubscribe!
    update!(status: 'unsubscribed')
  end

  def resubscribe!
    update!(status: 'active')
  end

  private

  def set_default_status
    self.status ||= 'active'
  end

  def downcase_email
    self.email = email.downcase.strip if email.present?
  end
end
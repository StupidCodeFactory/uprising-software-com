class Inquiry < ApplicationRecord
  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :company, length: { maximum: 100 }
  validates :phone, length: { maximum: 20 }
  validates :project_type, inclusion: { 
    in: ['ai-accelerated-development', 'rapid-prototyping', 'technical-architecture', 
         'code-modernization', 'technical-advisory', 'performance-optimization', 'other'] 
  }
  validates :budget_range, inclusion: { 
    in: ['under-25k', '25k-50k', '50k-100k', '100k-250k', '250k-500k', 'over-500k'] 
  }
  validates :message, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :status, inclusion: { in: ['new', 'contacted', 'qualified', 'proposal_sent', 'closed_won', 'closed_lost'] }

  scope :new_inquiries, -> { where(status: 'new') }
  scope :qualified, -> { where(status: 'qualified') }
  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) }

  before_validation :set_default_status, on: :create

  def status_label
    status.humanize
  end

  def qualified?
    status == 'qualified'
  end

  def closed?
    ['closed_won', 'closed_lost'].include?(status)
  end

  private

  def set_default_status
    self.status ||= 'new'
  end
end
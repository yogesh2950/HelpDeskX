class Ticket < ApplicationRecord
  attr_accessor :action
  attr_accessor :current_user

  belongs_to :user
  has_many :comments
  before_create :approval_request
  before_save :set_sla_policy, if: :priority_changed?
  before_validation :strip_params
  has_many :audit_logs
  after_save :log_changes

  enum :status, { 
    open: "open", 
    awaiting_approval: "awaiting_approval", 
    approved: "approved", 
    in_progress: "in_progress", 
    resolved: "resolved", 
    closed: "closed",
    rejected: "rejected"
  }, default: "open", validate: true

  enum :priority, {
    low: 0,
    medium: 1,
    high: 2,
    urgent: 3
  }, validate: true

  validates :title, presence: true, format: { with: /\A[a-zA-Z0-9][a-zA-Z0-9 ]+\z/, message: "can't start with the special char"}, length: { maximum: 30}, on: :create
  validates :description, presence: true, format: { with: /\A[a-zA-Z0-9][a-zA-Z0-9 ]+\z/, message: "can't start with the special char"}, length: {maximum: 50}, on: :create
  validates :priority, presence: true
  validates :rejection_message, presence: true, if: :rejected?
  validates :is_approval_required, inclusion: { in: [true, false] }
  
  # scope :name, ->{where (:attribute => value)}
  scope :by_status, ->(params){ where(status: params[:status]) }
  scope :by_order, ->(params) {
    # newest -> descending; oldest -> ascending
    filter = params[:sort] == "oldest" ? :asc : :desc
    order(created_at: filter)
  }
  scope :by_role, ->(role){ 
    filter = role == "admin"? :Ticket.all : :current_user.tickets.all
  }
  
  scope :order_by_priority, ->(params) {order( priority: params[:priority].to_sym)} 


  def strip_params
    self.title = title&.strip
    # &. =>  Safe Navigation Operator
    self.description = description&.strip
  end

  private

  def approval_request
    if self.is_approval_required
      self.status = "awaiting_approval"
    end
  end
  
  def log_changes
    # pp "Current Class", self.class.name
    # pp "Current Action", action
    # pp "Current User", current_user
    ActivityLogger.new().activity_log(saved_changes: saved_changes, type: self.class.name, action: action, current_user: current_user, ticket_id: self.id)
  end

  def set_sla_policy
    
    case self.priority
    when self.priority == "urgent"
      SlaPolicy.response_time = self.created_at + 1.hours
      SlaPolicy.resolution_time = self.created_at + 4.hours
    when self.priority == "high"
      SlaPolicy.response_time = self.created_at + 4.hours
      SlaPolicy.resolution_time = self.created_at + 24.hours
    when self.priority == "medium"
      SlaPolicy.response_time = self.created_at + 8.hours
      SlaPolicy.resolution_time = self.created_at + 48.hours
    when self.priority == "low"
      SlaPolicy.response_time = self.created_at + 24.hours
      SlaPolicy.resolution_time = self.created_at + (24 * 5).hours
    else
      errors.add("Invalid priority")
    end
  end

end

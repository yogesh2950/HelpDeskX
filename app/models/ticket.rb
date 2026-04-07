class Ticket < ApplicationRecord
  attr_accessor :action
  attr_accessor :current_user

  belongs_to :user
  belongs_to :sla_policy
  has_many :comments
  before_create :approval_request
  before_validation :strip_params
  has_many :audit_logs
  after_save :log_changes
  before_save :set_resolved_at, if: :will_save_change_to_status?
  before_save :validate_sla_policy, if: :will_save_change_to_status?
  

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
  validates :priority, presence: true, on: :create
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

  def set_resolved_at
    # Only set the timestamp if the status changed TO 'resolved'
    if status == "resolved" || status == "closed"
      self.resolved_at ||= Time.current
    end
  end

  def validate_sla_policy
    unless status == "resolved" || status == "closed"
      # render json: { message: "Ticket is not resolved or closed" }
      return false
    end

    if self.resolved_at <= self.sla_expires_at
      puts "TRUE"
      puts "Within Time"
      # pp sla_expires_at.class
      # pp resolved_at.class
      # self.within_time_diff = self.sla_expires_at - self.resolved_at
      self.within_time_diff = (self.sla_expires_at - self.resolved_at)
      # pp self.within_time_diff.seconds
      self.is_within_time = 1
    else
      puts "FALSE"
      puts "Sla Breach"
      # self.breach_time_diff = self.resolved_at - self.sla_expires_at.hour
      self.breach_time_diff = (self.resolved_at - self.sla_expires_at)
      # pp self.breach_time_diff
      self.is_within_time = 0
    end
  end
end

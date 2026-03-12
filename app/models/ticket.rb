class Ticket < ApplicationRecord
  belongs_to :user
  before_create :approval_request
  before_validation :strip_params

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
    high: 1,
    medium: 2,
    urgent: 3
  }, validate: true

  validates :title, presence: true, format: { with: /\A[a-zA-Z0-9][a-zA-Z0-9 ]+\z/, message: "title cant statrt with the space and specia char"}, length: { maximum: 30}, on: :create
  validates :description, presence: true, format: { with: /\A[a-zA-Z0-9][a-zA-Z0-9 ]+\z/, message: "desription cant start with space or special char"}, length: {maximum: 50}, on: :create
  validates :priority, presence: true
  validates :rejection_message, presence: true, if: :rejected?
  validates :is_approval_required, inclusion: { in: [true, false] }
  
  # validates :is_assigned, inclusion: {in: [true, false]}
  # validate :check_approval

  # scope :name, ->{where (:attribute => value)}
  scope :by_status, ->(params){ where(status: params[:status]) }
  scope :by_order, ->(params) {
    # newest -> descending; oldest -> ascending
    filter = params[:sort] == "newest" ? :desc : :asc
    order(created_at: filter)
  }
  scope :order_by_priority, ->(params) {order( priority: params[:priority].to_sym)} 


  def strip_params
    self.title = title&.strip
    # &. =>  Safe Navigation Operator
    self.description = description&.strip
    # self.status = status&.strip
  end
  
  def valid_status_change?(new_status)
    case status
    when "open"
      ["awaiting_approval", "rejected"].include?(new_status)
    when "awaiting_approval"
      ["approved", "rejected"].include?(new_status)
    when "approved"
      ["in_progress", "rejected"].include?(new_status)
    when "in_progress"
      ["resolved", "rejected"].include?(new_status)
    when "resolved"
      ["closed", "rejected"].include?(new_status)
    else
      false
    end
  end


  # def valid_status_change?(new_status)
  #   case status
  #   when "open"
  #     ["awaiting_approval", "rejected"].include?(new_status)
  #   when "awaiting_approval"
  #     ["approved", "rejected"].include?(new_status)
  #   when "approved"
  #     ["in_progress", "rejected"].include?(new_status)
  #   when "in_progress"
  #     ["resolved", "rejected"].include?(new_status)
  #   when "resolved"
  #     ["closed", "rejected"].include?(new_status)
  #   else
  #     false
  #   end
  # end

  private

  def approval_request
    if self.is_approval_required
      self.status = "awaiting_approval"
    end
  end

  # def check_approval
  # #   if self.is_approval_required === true
  # #     true
  # #   elsif self.is_approval_required === false
  # #     false
  # #   end

  #   unless [true, false].include?(:is_approval_required)
  #     errors.add(:is_approval_required, "is invalid.")
  #   end
  # end 
  
end

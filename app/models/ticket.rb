class Ticket < ApplicationRecord
  belongs_to :user
  after_create :approval_request
  

  enum :status, { 
    open: "open", 
    awaiting_approval: "awaiting_approval", 
    approved: "approved", 
    in_progress: "in_progress", 
    resolved: "resolved", 
    closed: "closed",
    rejected: "rejected"
 

  }, default: "open"

  enum :priority, {
     low: 0,
    high: 1,
    medium: 2,
    urgent: 3
  }

  validates :title, presence: true, format: { with: /\A[a-zA-Z0-9][a-zA-Z0-9 ]+\z/, message: "title cant statrt with the space and specia char"}, length: { maximum: 30}, on: :create
  validates :description, presence: true, format: { with: /\A[a-zA-Z0-9][a-zA-Z0-9 ]+\z/, message: "desription cant start with space or special char"}, length: {maximum: 50}, on: :create
  validates :priority, presence: true 

  # scope :name, ->{where (:attribute => value)}
  scope :by_status, ->(params){ where(status: params[:status]) }

  private

  def approval_request
    if self.is_approval_required
      self.status = "awaiting_approval"
    end
  end


end

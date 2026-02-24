class Ticket < ApplicationRecord
  belongs_to :user
  
  

  enum :status, { 
    open: "open", 
    awaiting_approval: "awaiting_approval", 
    approved: "approved", 
    in_progress: "in_progress", 
    resolved: "resolved", 
    closed: "closed" 
 

  }, default: "open"

  enum :priority, {
     low: 0,
    high: 1,
    medium: 2,
    urgent: 3
  }, default: 0

  validates :title, presence: true
  validates :description, presence: true

  


end

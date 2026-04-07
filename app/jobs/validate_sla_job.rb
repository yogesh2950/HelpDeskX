class ValidateSlaJob < ApplicationJob
  queue_as :default

  def perform(ticket)

    unless ticket.status == "resolved" || ticket.status == "closed"
      render json: { message: "Ticket is not resolved or closed" }
      return
    end

    if ticket.resolved_at <= ticket.sla_expires_at
      # puts "TRUE"
      # puts "Within Time"
      ticket.within_time = 1
      ticket.breach_time = 0
    else
      # puts "FALSE"
      # puts "Sla Breach"
      ticket.breach_time = 1
      ticket.within_time = 0
    end
    
  end
end

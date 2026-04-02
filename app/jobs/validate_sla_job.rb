class ValidateSlaJob < ApplicationJob
  queue_as :default

  def perform(ticket)
    if ticket.resolved_at <= ticket.sla_expires_at
      puts "TRUE"
      puts "Within Time"
      ticket.within_time = ticket.sla_expires_at - ticket.resolved_at    # In minutes
      pp ticket.within_time
    else
      puts "FALSE"
      puts "Sla Breach"
      ticket.breach_time = ticket.resolved_at - ticket.sla_expires_at    # In minutes
      pp ticket.breach_time
    end
  end
end

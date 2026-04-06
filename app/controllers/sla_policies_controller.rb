class SlaPoliciesController < ApplicationController
  # All Tickets
  def index
    unless current_user.role == "admin"
      render json: { message: "You're not authorized" }, status: :unprocessable_entity
      return
    end

    @ticket = Ticket.where(status: ["resolved","closed"])

    total = @ticket.count
    within = @ticket.where(is_within_time: 1).count
    breached = @ticket.where(is_within_time: 0).count
    percentage = total > 0 ? ((within.to_f/total)*100).round(2) : 0

    render json: {total_tickets: total, within_time: within, breached_time: breached, percentage: percentage, within_time_diff: "#{within_time_diff}hours", breach_time_diff: breach_time_diff}, status: :ok 
  end

  # All Agent's ticket
  def show
    unless current_user.role == "admin"
      render json: { message: "You're not authorized" }, status: :unprocessable_entity
      return
    end
    @total_tickets = Ticket.where(assigned_to: params[:id])

    @tickets = Ticket.where(status: ["resolved", "closed"], assigned_to: params[:id])

    @user = User.find_by(id: params[:id])

    total = @total_tickets.count
    total_resolved = @tickets.count
    percentage_resolved = total > 0 ? ((total_resolved.to_f/total)*100).round(2) : 0
    within = @tickets.where(is_within_time: 1).count
    breached = @tickets.where(is_within_time: 0).count
    percentage = total_resolved > 0 ? ((within.to_f/total_resolved)*100).round(2) : 0
    
    data = @tickets.map{ |ticket|
      {
        agent_id: ticket.assigned_to,
        ticket_id: ticket.id,
        ticket_priority: ticket.priority,
        ticket_within_time: ticket.first_response_at,
        ticket_expires_at: ticket.sla_expires_at,
        ticket_resolved_at: ticket.resolved_at,
        is_within_time: ticket.is_within_time,
        # within_time_diff: "#{ticket.within_time_diff} hours",
        within_time_diff: "#{(ticket.within_time_diff / 3600.0).round(2)} hours"
        # breach_time_diff: ticket.breach_time_diff
        breach_time_diff: "#{(ticket.breach_time_diff / 3600.0).round(2)} hours"
      }
    }

    urgent = []
    high = []
    medium = []
    low = []

    @tickets.map{ |ticket| 
      case ticket.priority
      when "urgent" then urgent << ticket.id
      when "high" then high << ticket.id
      when "medium" then medium << ticket.id
      when "low" then low << ticket.id
      end
      }

    resolved_by_priority = @tickets.map{ |ticket|
      {
        urgent: urgent.size,
        high: high.size,
        medium: medium.size,
        low: low.size
      }
    } 

    # pp "data", data
    
    render json: {summary: {total_tickets: total, total_resolved: total_resolved, percentage_resolved: percentage_resolved, within_time: within, breached_time: breached, percentage: percentage}, tickets_resolved_by_priority: {urgent: urgent.size, high: high.size, medium: medium.size, low: low.size}, data: data}, status: :ok 

    # render json: data, status: :ok
  end
end
  
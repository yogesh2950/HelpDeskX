class SlaPoliciesController < ApplicationController
  # All Tickets
  def index
    unless current_user.role == "admin"
      render json: { message: "You're not authorized" }, status: :unprocessable_entity
      return
    end

    @ticket = Ticket.where(status: ["resolved","closed"])

    total = @ticket.count
    within = @ticket.where(within_time: 1).count
    breached = @ticket.where(breach_time: 1).count
    percentage = total > 0 ? ((within.to_f/total)*100).round(2) : 0

    render json: {total_tickets: total, within_time: within, breached_time: breached, percentage: percentage}, status: :ok 
  end

  # All User's ticket
  def show
    unless current_user.role == "admin"
      render json: { message: "You're not authorized" }, status: :unprocessable_entity
      return
    end

    @tickets = Ticket.where(status: ["resolved", "closed"], assigned_to: params[:id])

    total = @tickets.count
    within = @tickets.where(within_time: 1).count
    breached = @tickets.where(breach_time: 1).count
    percentage = total > 0 ? ((within.to_f/total)*100).round(2) : 0
    
    data = @tickets.map{ |ticket|
      {
        ticket_id: ticket.id,
        is_within_time: ticket.within_time,
        is_ticket_breach: ticket.breach_time
      }}
    pp "data", data
    render json: {summary: {total_tickets: total, within_time: within, breached_time: breached, percentage: percentage}, data: data}, status: :ok 

    # render json: data, status: :ok
  end
end
  
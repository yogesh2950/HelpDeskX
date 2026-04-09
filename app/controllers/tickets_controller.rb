class TicketsController < ApplicationController
  before_action :set_ticket, only: [:show]
     
  def show
    @auditted = AuditLog.where(ticket_id: @ticket.id).order(created_at: :desc)
    # pp @auditted
    # @auditted.each do |audit|
    #   JSON.parse(audit.changes_made).each do |key, value|
    #       if key == "title" || key == "description"
    #         value.each do |string_title|
    #           string_title = string_title&.truncate(10)
    #           pp string_title
    #         end
    #       end
    #   end
    # end
    render ticket: @ticket, status: :ok
  end

  def create
    authorize @current_user, policy_class: TicketPolicy

    result = TicketService.new(current_user, action_name).create_ticket(ticket_params)
    if result[:success]
      @ticket = result[:ticket]
      render @ticket, status: :created
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def destroy
    authorize @current_user, policy_class: TicketPolicy

    result = TicketService.new(current_user, action_name).delete_ticket(params[:id])
    if result[:success]
      render json: {message: result[:message]}, status: :ok
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def index
    if current_user.admin?
      @tickets = Ticket.all
    elsif current_user.agent?
      @tickets = Ticket.where(assigned_to: current_user.id)
    else
      @tickets = Ticket.where(created_by: current_user.id)
    end
    # Sort by status
    @tickets = @tickets.by_role(show_params) if show_params[:role].present?
    @tickets = @tickets.by_status(show_params) if show_params[:status].present?
    @tickets = @tickets.by_order(show_params) if show_params[:sort].present?
    @tickets = @tickets.order_by_priority(show_params) if show_params[:priority].present?

    # render json: {ticket_count: @tickets.count, ticket:@tickets}, status: :ok
  end

  def update
    result = TicketService.new(current_user, action_name).update_ticket(update_params, params[:id])
    if result[:success]
      @ticket = result[:ticket]
      render @ticket, status: :ok
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def assign_agent
    # Admin assigns to agents
    authorize @current_user, policy_class: TicketPolicy
    result = TicketService.new(current_user, action_name).assign_ticket(assign_agent_params)
    if result[:success]
      @ticket = result[:ticket]
      render @ticket, status: :ok
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def approve_ticket
    # Ticket is approved by admin only
    authorize @current_user, policy_class: TicketPolicy
    result = TicketService.new(current_user, action_name).approve(approve_params, params[:id])
    if result[:success]
      # pp "hh", result[:ticket]
      @ticket = result[:ticket]
      # pp @ticket
      render @ticket, status: :ok
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  private

  def set_ticket
    @ticket = current_user.tickets.find_by(id: params[:id])
    unless @ticket.present?
      render json: { error: "Ticket not found" }, status: :not_found
      return
    end
    @auditted = AuditLog.where(ticket_id: @ticket.id)
  end

  def ticket_params
    params.permit(:title, :description, :priority, :is_approval_required)
  end

  def update_params
    params.permit(:title, :description, :priority, :status, :rejection_message)
  end

  def assign_agent_params
    params.permit(:ticket_id, :agent_id)
  end

  def show_params
    params.permit(:status, :sort, :priority)
  end

  def approve_params
    params.permit(:ticket_id, :rejection_message, :status, role: current_user.role)
  end
end

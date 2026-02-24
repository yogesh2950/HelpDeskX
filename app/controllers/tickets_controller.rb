class TicketsController < ApplicationController
     before_action :set_ticket, only: [:show, :destroy]

    def show
        render json: @ticket
    end

    def create
        @ticket = @current_user.tickets.new(ticket_params)
        if @ticket.save
            render json: {message: "ticket created", ticket: @ticket}, status: :created
        else
            render json:{error: "ticket is not created"}, status: :unprocessable_entity
        end
    end

    def  destroy
        if @current_user.admin?
            if @ticket.destroy
                render json: {message: "Ticket deleted successfully"}
            else
                render json: {error: @ticket.errors.full_messages}, status: :not_found
            end
        else
            render json: {error: "Admin access only !"}, status: :forbidden
        end

    end



    private

    def set_ticket
     @ticket = Ticket.find_by(id: params[:id])
      return if @ticket
       render json: { error: "Ticket not found" }, status: :not_found
    end

    def ticket_params
        params.permit(:title, :description, :status, :priority,)
    end
end

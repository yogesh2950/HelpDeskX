class SlaPoliciesController < ApplicationController
  # All Tickets
  def index
    unless current_user.role == "admin"
      render json: { message: "You're not authorized" }, status: :unprocessable_entity
      return
    end

    @ticket = Ticket.all
    render json: @ticket, status: :ok
    binding.pry 
  end

  # All User's ticket
  # def show
  # end
end

#json.array! @tickets, partial: "tickets/ticket", as: :ticket
#json.partial! "tickets/ticket", ticket: @ticket


if @tickets.present?
  json.total_count @tickets.count
  json.tickets do
    # json.array! @tickets, partial: 'tickets/ticket', as: :ticket
    json.array! @tickets do |ticket|
      json.partial! 'tickets/ticket', locals: {ticket: ticket} 
      # json.partial! 'tickets/ticket', ticket: ticket 
      end
    end
else
  json.status true
  json.total_count 0
  json.tickets []
end
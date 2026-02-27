json.extract! ticket, :id, :created_at, :updated_at
json.url ticket_url(ticket, format: :json)

json.ticket_id ticket_id
json.title ticket.title
json.description ticket.description
json.status ticket.status

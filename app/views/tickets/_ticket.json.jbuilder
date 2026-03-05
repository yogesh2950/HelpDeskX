json.extract! ticket, :id, :title, :description, :status
# json.url ticket_url(ticket, format: :json) 

json.ticket_id ticket.id 
json.title ticket.title 
json.description ticket.description 
json.status ticket.status
json.user_id

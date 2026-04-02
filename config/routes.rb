Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"


  # To get all users
  get '/users', to: "users#index"
  
  #To activate user
  patch "/users/active", to: "users#activate_user"
  
  # To update user
  patch '/users/update/:id', to: "users#update"

  # To login/ send otp
  post "/login", to: "users#login"
  
  # Verifying otp
  post "/verify", to: "users#verify_otp"

  # Creating user
  post "/users", to: "users#create"

  # Showing specific user
  get "/users/specific/:id", to: "users#show"

  # Inactive user
  patch "/users/deactive/:id", to: "users#deactivate_user"

  # Assiging roles [admin, user, agent]
  patch "/assign-role/:id", to: "users#assign_role"


  
  # Create ticket
  post "/tickets", to: "tickets#create"

  # get specific ticket
  get "/tickets/:id", to: "tickets#show"
  
  # To delete ticket
  delete "/tickets/:id", to: "tickets#destroy"
  # get "/unassigned", to: "tickets#unassigned"           # I'm using filter to ticket

  # get all tickets
  get "/tickets", to: "tickets#index"

  # Assign ticket to agent
  patch "/tickets/assign-agent", to: "tickets#assign_agent"
  
  # Ticket Approver
  patch "/tickets/approver/:id", to: "tickets#approve_ticket"  
  
  # Update ticket
  patch "/tickets/:id", to: "tickets#update"



  # Create Comment
  post "/tickets/:id/comments", to: "comments#create"

  # Get All Comment
  get "/tickets/:id/comments", to: "comments#index"

  # Show specific Comment
  get "/comments/:id", to: "comments#show"

  # Update specific Comment
  patch "/comments/:id", to: "comments#update"

  # Delete specific Comment
  delete "/comments/:id", to: "comments#destroy"

  # Importing state csv
  post '/imports/states', to: 'states#upload_states'
  
  # Importing city csv
  post '/imports/cities', to: 'cities#upload_cities'


  # Viewing all tickets sla_policies
  get '/tickets/view/sla-policies', to: 'sla_policies#index'

  # Viewing agent specific tickets sla_policies
  get '/tickets/view/sla-policies/:id', to: 'sla_policies#show'
end

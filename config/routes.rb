Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"

  get '/users', to: "users#index"
  
  #To activate user
  patch "/users/active", to: "users#activate_user"
  
  patch '/users/update/:id', to: "users#update"
  post "/login", to: "users#login"
  
  # Verifying otp
  post "/verify", to: "users#verify_otp"

  # Creating user
  post "/users", to: "users#create"

  # Showing specific user
  get "/users/specific/:id", to: "users#show"

  # Inactive user
  patch "/users/deactive/:id", to: "users#deactivate_user"

  patch "/assign-role/:id", to: "users#assign_role"



  post "/tickets", to: "tickets#create"
  get "/tickets/:id", to: "tickets#show"
  delete "/tickets/:id", to: "tickets#destroy"
  # get "/unassigned", to: "tickets#unassigned"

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
end

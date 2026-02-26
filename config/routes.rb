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
  
  patch '/users/:id', to: "users#update"
  post "/login", to: "users#login"
  
  # Creating user
  post "/users", to: "users#create"

  # Showing specific user
  get "/users/specific/:id", to: "users#show"

  # Inactive user
  delete "/users/:id", to: "users#destroy"

  patch "/assign-role/:id", to: "users#assign_role"



  post "/tickets", to: "tickets#create"
  get "/tickets/:id", to: "tickets#show"
  delete "/tickets/:id", to: "tickets#destroy"
  get "/unassigned", to: "tickets#unassigned"

  # get all tickets
  get "/tickets", to: "tickets#index"

  # Assign ticket to agent
  patch "/tickets/assign-agent", to: "tickets#assign_agent"
  
  # Update ticket
  patch "/tickets/:id", to: "tickets#update"
  
end

Rails.application.routes.draw do
  # Sidekiq Web UI (requires authentication via initializer)
  require "sidekiq/web"
  mount Sidekiq::Web => "/sidekiq"

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Anonymous task dashboard
  resource :dashboard, only: :show, controller: "dashboards"
  resources :tasks do
    member do
      patch :complete
      patch :undo_complete
    end
  end
  resource :profile, only: %i[show update], controller: "profiles"

  # Authentication
  get "login", to: "sessions#new", as: :login
  get "register", to: "registrations#new", as: :register
  post "register", to: "registrations#create"
  resource :session, only: %i[create destroy], controller: "sessions"

  resources :user_reminder_notifications, only: :update

  # ActionCable endpoint for WebSocket connections
  mount ActionCable.server => "/cable"

  # Defines the root path route ("/")
  root "dashboards#show"
end

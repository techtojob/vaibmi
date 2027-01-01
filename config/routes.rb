Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: "users/sessions" }

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  namespace :admin do
    root "dashboard#show"
    resources :posts do
      resource :publication, only: :create
    end
    resources :guests, only: %i[ index create destroy ] do
      resource :invitation, only: :create
    end
  end

  resource :invitation, only: %i[ edit update ]

  scope module: :blog, as: :blog do
    resources :posts, path: "blog", param: :slug, only: %i[ index show ]
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#show"
end

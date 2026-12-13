Rails.application.routes.draw do
  devise_for :users

  # Health check used by load balancers and uptime monitors.
  get "up" => "rails/health#show", as: :rails_health_check

  root "events#index"
  resources :events do
    resources :attendances, only: %i[ create destroy ]
  end
  resources :users, only: :show
end

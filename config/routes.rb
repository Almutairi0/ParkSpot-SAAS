Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  resource :registration, only: %i[ new create ]
  resources :permit_requests, only: %i[ index new create ]
  resources :reservations, only: %i[ index show new create ] do
    patch :cancel, on: :member
  end

  namespace :admin do
    root "dashboard#show"
    resource :occupancy, only: :show
    resources :lots, only: %i[ index show new create edit update ] do
      resources :spots, only: %i[ create update ]
    end
    resources :permit_requests, only: :index do
      member do
        patch :approve
        patch :reject
      end
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#home"
end

Rails.application.routes.draw do
  root 'pages#home'
  get 'about', to: 'pages#about'

  resources :cities, only: [:index, :show] do
    member do
      get :weather
      get :map_data
    end
  end

  resources :trips do
    member do
      patch :update_selections
      get :optimize_cost
    end
  end

  get 'search', to: 'search#index'

  # API routes for AJAX functionality
  namespace :api do
    resources :flights, only: [:index]
    resources :accommodations, only: [:index]
    resources :activities, only: [:index]
  end
end
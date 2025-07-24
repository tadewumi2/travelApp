Rails.application.routes.draw do
  root 'pages#home'
  get 'about', to: 'pages#about'

  resources :cities, only: [:index, :show]
  resources :trips
  get 'search', to: 'search#index'
end
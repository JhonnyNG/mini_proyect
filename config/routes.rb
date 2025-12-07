Rails.application.routes.draw do
  devise_for :users

  resources :articles do
    # Ruta para ver borradores
    get 'drafts', on: :collection

    member do
      patch :publish
      patch :unpublish
    end

    # Comentarios del blog principal
    resources :comments, only: [:create, :destroy]
  end

  root 'articles#index'
  get '/dashboard', to: 'dashboard#index', as: 'dashboard'

  namespace :api, defaults: { format: :json } do
    post 'auth/login', to: 'auth#login'
    post 'auth/register', to: 'auth#register'

    resources :articles do
      member do
        patch :publish
        patch :unpublish
      end
      resources :comments, only: [:create, :destroy]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end

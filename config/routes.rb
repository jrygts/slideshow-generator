Rails.application.routes.draw do
  devise_for :users

  get "up" => "rails/health#show", as: :rails_health_check

  authenticated :user do
    root "slideshows#index", as: :authenticated_root
  end

  root "home#index"

  resources :slideshows do
    member do
      get :status
      post :generate
      post :regenerate
    end
  end

  resource :settings, only: %i[show update]
end
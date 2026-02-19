Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  devise_for :users, controllers: { registrations: 'registrations' }

  root "articles#index"

  resources :articles do
    resources :comments, only: %i[create update destroy] do
      resources :reactions, only: %i[create destroy]
    end
    resources :reactions, only: %i[create destroy]
  end

  resources :follows, only: %i[create destroy]
  resources :notifications, only: %i[index update]
  resource :notification_setting, only: %i[edit update], path: :notification_settings
end


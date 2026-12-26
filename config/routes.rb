Rails.application.routes.draw do
  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end

  devise_for :users, controllers: {
    registrations: "users/registrations"
  }
  get "up" => "rails/health#show", as: :rails_health_check

  root "home#top"
  get "dashboard", to: "dashboards#show", as: :dashboard
  get "privacy", to: "pages#privacy", as: :privacy
  get "terms", to: "pages#terms", as: :terms

  resource :account, only: :show, controller: "accounts" do
    resource :password, only: %i[edit update], module: :account
  end

  resources :categories, only: %i[index show new create edit update destroy]
  resources :units, only: %i[destroy]
  resources :goals, only: %i[index new create show edit update destroy] do
    resources :records, only: %i[index edit update destroy]
  end
  resources :records, only: %i[new create]
end
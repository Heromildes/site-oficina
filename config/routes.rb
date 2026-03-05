Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: 'users/sessions' }, skip: [:registrations]
  
  # Root route - Site principal (landing page)
  root 'pages#index'
  
  # Sistema (dashboard) - requer autenticação
  get 'sistema', to: 'home#index', as: :sistema
  
  # Main routes
  resources :clients
  resources :vehicles
  resources :service_orders do
    member do
      get :print
    end
    resources :service_order_parts, only: [:index]
  end
  resources :inventories do
    collection do
      get :curva_abc
      get :json_list, format: :json
    end
  end
  resources :companies, only: [:show, :edit, :update, :create]
  resources :financial_transactions do
    collection do
      get :pdf
    end
  end
  resources :accounts_payables do
    member do
      patch :confirm_payment
    end
    collection do
      get :report
    end
  end
  resources :accounts_receivables do
    member do
      patch :confirm_receipt
    end
    collection do
      get :report
    end
  end
  resources :users do
    collection do
      get :finished_orders
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end

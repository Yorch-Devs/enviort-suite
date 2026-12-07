# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :admin do
    get '/', to: 'pages#index'
    get 'billing', to: 'billing#index', as: 'billing'
    get 'billing/tenant_invoice/:id', to: 'billing#tenant_invoice', as: 'tenant_invoice'
    resources :users
    resources :tenant_systems, only: %i[show edit update]
  end

  namespace :public do
    resources :shipments, only: %i[show] do
      resources :packages, only: %i[show]

      member do
        get 'receipt', to: 'shipments#receipt'
        get 'tickets', to: 'shipments#tickets'
      end
    end
  end

  namespace :reports do
    resources :user_sales, only: %i[index show]
    resources :trips, only: %i[index show]
  end

  get 'reports', to: 'reports#index'

  resources :packages_statuses, only: %i[index] do
    collection do
      get 'packages', to: 'packages_statuses#packages'
      patch 'status', to: 'packages_statuses#update_status'
    end
  end

  resources :shipping_labels, only: %i[index] do
    collection do
      get 'packages', to: 'shipping_labels#packages'
      get 'attach', to: 'shipping_labels#attach'
      patch 'attach', to: 'shipping_labels#attach_update'
    end
  end

  resources :customers

  resources :shipments, except: %i[new] do
    resources :payments, only: %i[new create destroy]
    resources :packages, except: %i[index]

    member do
      get 'customer/edit', to: 'shipments#edit_customer'
      patch 'customer/update', to: 'shipments#update_customer'

      get 'recipient/edit', to: 'shipments#edit_recipient'
      patch 'recipient/update', to: 'shipments#update_recipient'

      patch 'customer', to: 'shipments#assign_customer'
      post 'customer/search', to: 'shipments#search_customers'

      patch 'recipient', to: 'shipments#assign_recipient'
      post 'recipient/search', to: 'shipments#search_recipients'

      get 'confirm', to: 'shipments#confirm'
      patch 'confirm', to: 'shipments#shipment_confirm'

      patch 'status', to: 'shipments#update_status'
    end
  end

  resources :trips do
    member do
      get 'expenses', to: 'trips#expenses'
    end

    resources :expenses, except: %i[show new]
  end

  resources :expenses, only: %i[index] do
    collection do
      get 'trip/:trip_id', to: 'expenses#trip_expenses', as: 'trip_expenses'
    end
  end

  resources :recipients
  resources :products

  scope :session do
    get 'login', to: 'session#login'
    post 'create', to: 'session#create', as: 'session_create'
    delete 'logout', to: 'session#logout'

    get 'forgot_password', to: 'session#forgot_password'
    post 'forgot_password', to: 'session#forgot_password_update'

    get 'reset_password/:reset_password_token', to: 'session#reset_password'
    patch 'reset_password', to: 'session#reset_password_update'
  end

  get 'suspended', to: 'pages#tenant_suspended', as: 'tenant_suspended'

  root 'dashboard#index'

  mount LetterOpenerWeb::Engine, at: '/letter_opener' if defined?(LetterOpenerWeb) && Rails.env.development?

  scope :webhooks do
    post 'tenant/event', to: 'webhooks/tenant#event'
  end
end

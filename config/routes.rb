Rails.application.routes.draw do
  # Devise routes for admin authentication
  devise_for :users, controllers: {
    omniauth_callbacks: 'users/omniauth_callbacks'
  }

  devise_scope :users do
    delete 'sign_out', to: 'devise/sessions#destroy', as: :destroy_user_session
  end
  # Public routes
  root 'pages#home'

  # Static pages
  get 'approach', to: 'pages#approach'
  get 'privacy-policy', to: 'pages#privacy_policy', as: 'privacy_policy'
  get 'terms', to: 'pages#terms', as: 'terms'

  # Services
  resources :services, only: [:index, :show], path: 'services'

  # Case studies
  resources :case_studies, only: [:index, :show], path: 'case-studies'

  # Blog (insights)
  resources :blog_posts, only: [:index, :show], path: 'insights' do
    collection do
      get 'category/:category', to: 'blog_posts#index', as: 'blog_posts_category'
    end
  end

  # Contact and inquiries
  get 'contact', to: 'inquiries#new'
  resources :inquiries, only: [:new, :create]
  get 'contact-us', to: 'inquiries#new', as: 'contact_us'

  # Newsletter subscriptions
  resources :newsletter_subscribers, only: [:create] do
    collection do
      get 'unsubscribe', to: 'newsletter_subscribers#unsubscribe'
    end
  end

  # Admin panel (hidden from public)
  namespace :admin do
    root 'dashboard#index'
    get 'dashboard', to: 'dashboard#index'

    resources :inquiries, only: [:index, :show, :update, :destroy]
    resources :blog_posts do
      member do
        get 'preview'
      end
    end
    resources :images, only: [:create]
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end

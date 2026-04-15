Rails.application.routes.draw do
  # Devise para Seller
  devise_for :sellers, controllers: {
    sessions: 'sellers/sessions'
  }

  # Redireciona raiz para leads
  root to: redirect('/webapp/leads')

  # Healthcheck
  get "up" => "rails/health#show", as: :rails_health_check

  # Namespace webapp
  namespace :webapp do
    # Leads
    resources :leads, only: %i[index show new create update] do
      collection { post :bulk_action }
      member do
        patch :archive
        patch :close_deal
        patch :propose
        patch :favorite
        patch :move_stage
      end
      resources :messages,   only: [:create]
      resources :activities, only: [:create]
    end

    # Dashboard
    get  'dashboard',        to: 'dashboards#index',        as: :dashboard
    get  'charts/:type',     to: 'charts#show',             as: :charts

    # Gestão
    resources :company_overviews, only: [:index] do
      collection do
        post "congratulate/:seller_id", to: "company_overviews#congratulate", as: :congratulate
      end
    end

    # Funil Kanban
    get  'leads_funnel',     to: 'leads_funnel#index',      as: :leads_funnel

    # Bolsão
    resources :bucket_leads, only: [:index] do
      member { patch :claim }
    end

    # Usuários
    resources :sellers, only: %i[index show new create edit update]

    # Distribuição
    resources :distribution_lines, only: %i[index new create edit update destroy] do
      collection { patch :reorder }
      member      { patch :toggle }
    end

    # Relatórios
    scope :reports do
      get 'geral',            to: 'reports#geral',            as: :reports_geral
      get 'visits_and_closed',to: 'reports#visits_and_closed',as: :reports_visits_and_closed
      get 'performance',      to: 'reports#performance',      as: :reports_performance
      get 'by_source',        to: 'reports#by_source',        as: :reports_by_source
      get 'by_type',          to: 'reports#by_type',          as: :reports_by_type
      get 'leads',            to: 'reports#leads',            as: :reports_leads
      get 'usage',            to: 'reports#usage',            as: :reports_usage
      get 'by_property',      to: 'reports#by_property',      as: :reports_by_property
    end

    # Configurações e outros módulos
    resources :companies,               only: %i[index new create edit update destroy]
    resources :lead_source_integrations,only: %i[index new create destroy]
    resources :lead_source_configs,     only: %i[index new create edit update destroy]
    resources :lost_reason_configs,     only: %i[index new create edit update destroy]
    resources :tags,                    only: %i[index new create edit update destroy]
    resources :push_subscriptions,      only: [:create]

    resource :whatsapp_config, only: %i[show edit update] do
      get :test_connection, on: :member
    end

    get  'settings',              to: 'settings#index',             as: :settings
    get  'alerts',                to: 'alerts#index',               as: :alerts
    get  'usage_control',         to: 'usage_control#index',        as: :usage_control
    get  'lead_from_spreadsheet', to: 'lead_from_spreadsheet#index',as: :lead_from_spreadsheet

    # Badge de navegação (JSON)
    get  'navigation_badge',      to: 'navigation_badge#index',     as: :navigation_badge

    # Multi-login
    get  'set_multi_user',        to: 'multi_users#set',            as: :set_multi_user

    # Webhook credentials
    post 'web_push_credentials',  to: 'push_subscriptions#create',  as: :web_push_credentials
  end

  # Webhooks externos (fora do namespace webapp)
  namespace :webhooks do
    post 'facebook', to: 'facebook#receive'
    get  'facebook', to: 'facebook#verify'
    get  'whatsapp', to: 'whatsapp#verify'
    post 'whatsapp', to: 'whatsapp#receive'
  end
end

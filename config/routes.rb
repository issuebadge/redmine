RedmineApp::Application.routes.draw do
  # Settings
  get 'admin/issuebadge', to: 'issuebadge_settings#index', as: 'issuebadge_settings'
  post 'admin/issuebadge', to: 'issuebadge_settings#update'
  post 'admin/issuebadge/test_connection', to: 'issuebadge_settings#test_connection'

  # Badge Templates
  resources :issuebadge_badges, only: [:index] do
    collection do
      post :sync
    end
  end

  # Issued Badges
  resources :issuebadge_issues, except: [:edit, :update] do
    member do
      get :certificate
    end
  end
end

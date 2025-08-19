Rails.application.routes.draw do
  # Ressources pour les quêtes avec des actions personnalisées
  resources :quests do
    member do
      post 'accept', to: 'quests#accept'  # Supprimer le /:character_id
      post 'advance/:character_id', to: 'quests#advance_step', as: 'advance_step'
    end
  end
  # Routes pour le marketplace
resources :marketplace, only: [:index, :show] do
  collection do
    get :my_sales
  end
  
  member do
    post :buy
    delete :cancel
  end
end

# Routes pour vendre des objets
get '/marketplace/sell/:item_id', to: 'marketplace#sell', as: 'sell_item_marketplace'
post '/marketplace/sell/:item_id', to: 'marketplace#create_sale', as: 'create_sale_marketplace'
  # Ressources pour les PNJs
  resources :pnjs
  
  # Ressources pour les personnages
  resources :characters do
    # Route nestée pour les quêtes d'un personnage
    get 'quests', on: :member
    post :equip_item
      post :unequip_item
      post :unequip_all
  end
  
  resources :battles do
    member do
      post :perform_action
      post :auto_battle
      post :execute_single_turn  # Nouvelle route pour un tour unique
    end
  end
  # Route pour les classes
  get 'classes', to: 'classes#index'
  
  # Routes d'authentification
  get 'signup', to: 'users#new', as: 'signup'
  post 'users', to: 'users#create'
  get 'login', to: 'sessions#new', as: 'login'
  post 'login', to: 'sessions#create'
  get 'logout', to: 'sessions#destroy', as: 'logout'
  
  # Ressources pour les utilisateurs
  resources :users
  
  # Route par défaut (racine)
  root 'home#index'
end
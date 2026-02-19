Rails.application.routes.draw do
  devise_for :users,
    path: "auth",
    path_names: {
      sign_in: "login",
      sign_out: "logout",
      registration: "register"
    },
    controllers: {
      sessions:      "api/v1/auth/sessions",
      registrations: "api/v1/auth/registrations"
    }

  namespace :api do
    namespace :v1 do
      # Projects
      resources :projects, only: [:index, :create, :show, :update, :destroy] do
        member do
          get  :activities
          post :invite
        end

        # Tasks nested under projects
        resources :tasks, only: [:index, :create] do
          member do
            patch :status
          end
        end
      end

      # Tasks (standalone for update/delete)
      resources :tasks, only: [:show, :update, :destroy] do
        member do
          patch :status
        end
        resources :comments, only: [:index, :create, :destroy]
        resources :labels,   only: [:index]
      end

      # Labels
      resources :labels, only: [:create, :update, :destroy]

      # Current user
      get "users/me", to: "profiles#show"
    end
  end
end

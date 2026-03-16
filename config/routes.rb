Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Root
  root "home#show"

  # Authentication
  resource :session, only: [ :new, :create, :destroy ]
  resource :registration, only: [ :new, :create ]

  # Profile
  resource :profile, only: [ :show, :edit, :update ]

  # Subjects with wizard
  resources :subjects do
    member do
      post :pause
      post :resume
    end

    resource :wizard, only: [ :show, :update ], controller: "subjects/wizard"
    resource :progress, only: [ :show ], controller: "subjects/progress"
    resources :homeworks, only: [ :index ], controller: "subjects/homeworks"
    resources :knowledge_tests, only: [ :index ], controller: "subjects/knowledge_tests"
  end

  # Homeworks
  resources :homeworks, only: [ :show ] do
    member do
      post :start
      post :complete
      post :skip
    end

    resource :reading, only: [ :show ], controller: "homeworks/readings" do
      post :complete, on: :member
    end

    resource :quiz, only: [ :show ], controller: "homeworks/quizzes" do
      post :submit, on: :member
      get :results, on: :member
    end
  end

  # Knowledge Tests
  resources :knowledge_tests, only: [ :show ] do
    member do
      post :start
      post :submit
      get :results
    end
  end
end

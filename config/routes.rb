Rails.application.routes.draw do
  root "welcome#index"
  get "welcome", to: "welcome#index", as: :welcome

  resource :session, only: %i[ new create destroy ]

  get "instructor", to: "instructor_dashboard#show", as: :instructor_dashboard
  get "student", to: "student_dashboard#show", as: :student_dashboard
  get "student/courses/:course_id", to: "student_courses#show", as: :student_course

  resource :profile, only: %i[ edit update ]
  resources :students

  resources :courses do
    get "statistics", to: "course_statistics#show", as: :statistics
    resources :assessment_items, only: %i[ new create edit update destroy ]
    resources :enrollments, only: %i[ index create destroy ] do
      resources :grades, only: %i[ index new create edit update destroy ]
    end
  end

  namespace :api do
    namespace :v1 do
      post "sessions", to: "sessions#create"
      get "transcript", to: "transcripts#show"
      post "grades", to: "grades#create"
      resources :students, only: %i[ index show create update destroy ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end

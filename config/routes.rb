# frozen_string_literal: true

Rails.application.routes.draw do
  resources :users, only: [:create]

  resource :user, only: [:show, :destroy]

  resources :todos do
    member do
      put 'complete'
      put 'incomplete'
    end
  end
# Nit: avoid nested routes to avoid bloated controllers with complicate db queries
# todo_lists/1/todos/1
  resources :todo_lists
    resources :todos do
      member do
        put 'complete'
        put 'incomplete'
      end
    end
  end
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end

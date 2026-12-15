# frozen_string_literal: true

Rails.application.routes.draw do
  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
  root to: 'home#index'

  resources :collections, except: %i[destroy show] do
    post 'fetch', on: :member
    post 'retry', on: :member
  end

  resources :registration_jobs, only: %i[index create new]

  mount MissionControl::Jobs::Engine, at: '/jobs'
end

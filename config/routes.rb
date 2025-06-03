# frozen_string_literal: true

Simpler.application.routes do
  get '/tests', 'tests#index'
  get '/tests/plain', 'tests#plain'
  post '/tests', 'tests#create'
  get '/tests/:id', 'tests#show'
end

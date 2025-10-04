Simpler.application.routes do
  get '/tests', 'tests#index'
  post '/tests', 'tests#create'
  get '/tests/plain', 'tests#plain'
  get '/tests/json', 'tests#json'
  get '/tests/server_error', 'tests#server_error'
  get '/tests/:id', 'tests#show'
end

Simpler.application.routes do
  get '/tests', 'tests#index'
  get '/tests/json', 'tests#json'
  post '/tests', 'tests#create'
end

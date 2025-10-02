Simpler.application.routes do
  get '/tests', 'tests#index'
  post '/tests', 'tests#create'
  get '/tests/plain', 'tests#plain'
  get '/tests/json', 'tests#json'
end

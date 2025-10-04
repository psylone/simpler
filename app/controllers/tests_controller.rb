require 'pry'
class TestsController < Simpler::Controller

  # HTML (шаблон). GET /tests 
  def index
    @time = Time.now
  end

  # curl.exe -X POST http://localhost:9292/tests
  def create
    headers['Content-Type'] = 'text/plain'
    headers['X-Custom-Header'] = 'SimplerFramework'
    status 201 # В логах будет статус 201, если не указать status то будет дефольтный 200-й
    render plain: "Test created successfully!"
  end

  # Для проверки plain. GET /tests/plain
  def plain
    headers['Content-Type'] = 'text/plain; charset=utf-8'
    render plain: "Plain text response"
  end

  # Для проверки json. GET /tests/json
  def json
    render json: { message: "Hello from JSON", data: [1, 2, 3], time: Time.now }
  end

  def server_error
    status 500 # В логах будет статус 500
    render json: { error: "Internal server error", code: 500 }
  end
  
  def show
    test_id = params[:id]
    @test = Test.all.find {|t| t.id == test_id }
    
    if @test
      render json: {message: "Test with id #{test_id} is found! #{@test.title} - #{@test.level} "}
    else
      render json: {error: "Test with id #{test_id} is not found"}
    end
  end
end

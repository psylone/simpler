class TestsController < Simpler::Controller

  # HTML (шаблон). GET /tests 
  def index
    @time = Time.now
  end

  # curl.exe -X POST http://localhost:9292/tests
  def create
    status 201 # В логах будет статус 201, если не указать status то будет дефольтный 200-й
    render plain: "Test created successfully!"
  end

  # Для проверки plain. GET /tests/plain
  def plain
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
end

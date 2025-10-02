class TestsController < Simpler::Controller

  # HTML (шаблон). GET /tests 
  def index
    @time = Time.now
  end

  def create

  end

  # Для проверки plain. GET /tests/plain
  def plain
    render plain: "Plain text response"
  end

  # Для проверки json. GET /tests/json
  def json
    render json: { message: "Hello from JSON", data: [1, 2, 3], time: Time.now }
  end
end

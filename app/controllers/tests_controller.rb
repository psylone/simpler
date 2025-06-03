class TestsController < Simpler::Controller

  def index
    @time = Time.now
  end

  def create
    render plain: "Plain text response"
  end

  def json
    render json: { status: 'ok', time: Time.now }
  end
end

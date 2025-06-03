class TestsController < Simpler::Controller

  def index
    @time = Time.now
  end

  def create
    render json: { message: 'Created successfully' }, status: 201
  end

  def plain
    render plain: "Time.now: #{Time.now}\n"
  end
end
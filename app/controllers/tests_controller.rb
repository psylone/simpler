class TestsController < Simpler::Controller

  def index
    @time = Time.now
    render 'tests/index'
  end

  def create
  end

end

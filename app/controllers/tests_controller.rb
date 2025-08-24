class TestsController < Simpler::Controller
  def index
    render plain: 'Plain text response', status: 201, headers: { 'X-Custom' => 'Value' }
  end

  def show
    render plain: "Show test #{params[:id]}"
  end
end

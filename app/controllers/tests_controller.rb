# frozen_string_literal: true

class TestsController < Simpler::Controller
  def index
    @time = Time.now
  end

  def create
    render json: { message: 'Created successfully' }, status: 201
  end

  def plain
    headers['X-Time-Header'] = Time.now.to_s
    render plain: "Time.now: #{Time.now}\n"
  end
end

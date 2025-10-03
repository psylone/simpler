require_relative 'view'
require_relative 'response_renderer'

module Simpler
  class Controller
    attr_reader :name, :request, :response

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
      @env = env
      @render_options = nil
    end

    def make_response(action)
      @env['simpler.controller'] = self
      @env['simpler.action'] = action
      @env['simpler.controller_binding'] = binding
      send(action)
      write_response

      @response.finish
    end

    def status(code)
      @response.status = code
    end
    
    def headers
      @response.headers
    end
    
    private

    def extract_name
      self.class.name.match('(?<name>.+)Controller')[:name].downcase
    end

    def write_response      
      renderer = ResponseRenderer.new(@response, @env)
      
      if @render_options
        body = renderer.render(@render_options)
      else
        # Например, если в action-е index не указан render json: или render plain: 
        # то автоматический рендерится views/users/index.html.erb. Поэтому передаем nil
        body = renderer.render(nil)
      end
      
      @response.write(body)
    end

    def params
      @request.params
    end

    def render(options)
      @render_options = options
    end
  end
end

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
      request_params = @request.params || {}
      route_params = @env['simpler.route_params'] || {}
      
      converted_route_params = route_params.transform_values do |value|
        if value.is_a?(String) && value.match?(/^\d+$/)
          # Переводим в integer, т.к Sequel ожидает integer
          # Если не перевести то получим Sequel::Error: Invalid filter expression: "1"
          value.to_i
        else
          value
        end
      end
      
      request_params.merge(converted_route_params)
    end

    def render(options)
      @render_options = options
    end
  end
end

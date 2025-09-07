require_relative 'view'

module Simpler
  class Controller

    attr_reader :name, :request, :response

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
    end

    def make_response(action)
      @request.env['simpler.controller'] = self
      @request.env['simpler.action'] = action

      set_default_headers
      send(action)
      write_response

      @response.finish
    end

    private

    def extract_name
      self.class.name.match('(?<name>.+)Controller')[:name].downcase
    end

    def set_default_headers
      @response['Content-Type'] = 'text/html'
    end

    def write_response
      body = render_body

      @response.write(body)
    end

    def render_body
      View.new(@request.env).render(binding)
    end

    def params
      add_id_params
      @request.params
    end

    def add_id_params
      path_parts = @request.env['REQUEST_PATH'].split('/')
      @request.params[:id] = path_parts.last if path_parts.last[/^\d+$/]
    end

    def status(code)
      @response.status = code
    end

    def headers
      @response.headers
    end

    def render(template)
      @request.env['simpler.template'] = template
      @request.env['simpler.template_format'] = template_format
    end

  end
end

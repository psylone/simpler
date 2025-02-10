require_relative 'view'
require 'rack'

module Simpler
  class Controller

    attr_reader :name, :request, :response

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
      @route_params = env["simpler.route_params"] || {}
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
      if @request.env["simpler.plain_text"]
        @response["Content-Type"] = "text/plain"
        @request.env["simpler.plain_text"]
      else
        View.new(@request.env).render(binding)
      end
    end

    def params
      @route_params || {}
      @request.params.merge(@route_params)
    end

    def render(template = nil, plain = nil)
      if plain
        @request.env['simpler.plain_text'] = plain
      else
        @request.env['simpler.template'] = template
      end
    end

    def status(status_code)
      @response.status = status_code
    end

    def headers
      @response
    end
  end
end

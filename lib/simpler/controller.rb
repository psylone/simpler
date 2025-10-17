require_relative 'view'

module Simpler
  class Controller

    attr_reader :name, :request, :response

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
      @render_options = nil
    end

    def make_response(action)
      @request.env['simpler.controller'] = self
      @request.env['simpler.action'] = action

      set_default_headers
      send(action)
      write_response

      @response.finish
    end

    def render(options)
      case options
      when String, Symbol
        @request.env['simpler.template'] = options.to_s
      when Hash
        @render_options = options
      end
    end

    def status(code)
      @response.status = code
    end

    def headers
      @response
    end

    def params
      @request.params.merge(@request.env['simpler.route_params'] || {})
    end

    private

    def extract_name
      self.class.name.match('(?<name>.+)Controller')[:name].downcase
    end

    def set_default_headers
      @response['content-type'] ||= 'text/html'
      @response.status ||= 200
    end

    def write_response
      body = if @render_options&.key?(:plain)
               @render_options[:plain]
             else
               render_body
             end

      @response.write(body)
    end

    def render_body
      View.new(@request.env).render(binding)
    end

  end
end

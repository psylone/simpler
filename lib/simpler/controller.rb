require_relative 'view'

module Simpler
  class Controller
    attr_reader :name, :request, :response

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
      @render_options = {}
    end

    def make_response(action)
      @request.env['simpler.controller'] = self
      @request.env['simpler.action'] = action

      send(action)
      write_response

      @response.finish
    end

    def params
      @request.params.merge(@request.env['simpler.route_params'])
    end

    private

    def extract_name
      self.class.name.match('(?<name>.+)Controller')[:name].downcase
    end

    def write_response
      body = if @render_options.any?
               render_from_options
             else
               render_body
             end

      @response.write(body)
    end

    def render_body
      View.new(@request.env).render(binding)
    end

    def params
      @request.params
    end

    def render(options)
      if options.is_a?(Hash)
        @render_options = options
      else
        @request.env['simpler.template'] = options
      end
    end

    def render_from_options
      options = @render_options

      @response.status = options[:status] if options[:status]

      options[:headers]&.each { |key, value| @response[key] = value }

      if options.key?(:plain)
        @response['Content-Type'] = 'text/plain'
        options[:plain]
      elsif options.key?(:json)
        @response['Content-Type'] = 'application/json'
        options[:json].to_json
      elsif options.key?(:html)
        @response['Content-Type'] = 'text/html'
        options[:html]
      else
        ''
      end
    end
  end
end

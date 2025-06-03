# frozen_string_literal: true

require 'json'
require_relative 'view'

module Simpler
  class Controller
    attr_reader :name, :request, :response

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
      @env = env
    end

    def make_response(action)
      @request.env['simpler.controller'] = self
      @request.env['simpler.action'] = action

      set_default_headers
      send(action)
      write_response

      @response.finish
    end

    def headers
      @response.headers
    end

    private

    def extract_name
      self.class.name.match('(?<name>.+)Controller')[:name].downcase
    end

    def set_default_headers
      @response['Content-Type'] ||= 'text/html'
    end

    def write_response
      @response.write(render_body)
    end

    def render_body
      return render_json   if json_response?
      return render_plain  if plain_response?

      render_template
    end

    def plain_response?
      @env.key?('simpler.plain')
    end

    def json_response?
      @env.key?('simpler.json')
    end

    def render_plain
      @response['Content-Type'] = 'text/plain'
      @env['simpler.plain']
    end

    def render_json
      @response['Content-Type'] = 'application/json'
      JSON.generate(@env['simpler.json'])
    end

    def render_template
      View.new(@env).render(binding)
    end

    def params
      return @params if @params

      @params = @request.params.transform_keys(&:to_sym)
      route_params = @env['simpler.route_params']&.transform_keys(&:to_sym)
      @params.merge!(route_params) if route_params
      @params
    end

    def render(options)
      case options
      when String, Symbol
        @env['simpler.template'] = options.to_s
      when Hash
        @response.status = options.delete(:status) if options.key?(:status)
        if options[:plain]
          @env['simpler.plain'] = options[:plain].to_s
        elsif options[:json]
          @env['simpler.json'] = options[:json]
        else
          raise ArgumentError, "Unknown render option: #{options.keys.join(', ')}"
        end
      else
        raise ArgumentError, "Invalid argument for render: #{options.inspect}"
      end
    end
  end
end

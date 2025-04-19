require_relative 'view'
require 'byebug'
module Simpler
  class Controller
    PLAIN_TEXT_CONTENT_TYPE = "text/plain".freeze

    attr_reader :name, :request, :response, :params

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
    end

    def make_response(action)
      @request.env['simpler.controller'] = self
      @request.env['simpler.action'] = action

      set_params
      set_default_headers
      send(action)
      write_response

      @response.finish
    end

    def params
      @request.params
    end

    private

    def extract_name
      self.class.name.match('(?<name>.+)Controller')[:name].downcase
    end

    def set_default_headers
      @response['Content-Type'] = 'text/html'
    end

    def write_response
      unless content_type_text_plain?
        body = render_body

        @response.write(body)
      end
    end

    def render_body
      View.new(@request.env).render(binding)
    end

    def set_params
      key_param = @request.env['simpler.key_path_param']
      value_param = @request.env['simpler.value_path_param']

      if key_param && value_param
        @request.params[key_param] = value_param
      end
    end

    def render(template = nil, **options)
      if options.has_key?(:plain)
        @response['Content-Type'] = 'text/plain'

        plain_text = options[:plain]

        @response.body = [plain_text]
      else
        @request.env['simpler.template'] = template
      end
    end

    def status(code)
      @response.status = code
    end

    def headers
      @response.headers
    end

    def content_type_text_plain?
      @response['Content-Type'] == PLAIN_TEXT_CONTENT_TYPE
    end

  end
end

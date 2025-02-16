require_relative "view"

module Simpler
  class Controller
    attr_reader :name, :request, :response

    def initialize(env)
      @name = extract_name
      @request = Rack::Request.new(env)
      @response = Rack::Response.new
    end

    def make_response(action)
      @request.env["simpler.controller"] = self
      @request.env["simpler.action"] = action
      status(201)

      send(action)
      write_response

      @response.finish
    end

    def status(status = 200)
      @response.status = status
    end

    private

    def extract_name
      self.class.name.match("(?<name>.+)Controller")[:name].downcase
    end



    def write_response
      body = render_body

      @response.write(body)
    end

    def render_body
      View.new(@request.env).render(binding)
    end

    def params
      @request.env["simpler.params"]
    end

    def render(template)
      if template.key?(:plain)
        @response["Content-Type"] = 'text/plain'
        @request.env["simpler.template"] = template[:plain]
      else
        @response["Content-Type"] = "text/html"
        @request.env["simpler.template"] = template
      end
    end
  end
end

# frozen_string_literal: true

require_relative 'router/route'

module Simpler
  class Router
    def initialize
      @routes = []
    end

    def get(path, route_point)
      add_route(:get, path, route_point)
    end

    def post(path, route_point)
      add_route(:post, path, route_point)
    end

    def route_for(env)
      method = env['REQUEST_METHOD'].downcase.to_sym
      path = env['PATH_INFO']

      route = @routes.find { |r| r.match?(method, path) }
      return unless route

      env['simpler.route_params'] = route.extract_params(path)
      route
    end

    private

    def add_route(method, path, route_point)
      controller_name, action = route_point.split('#')
      controller = controller_from_string(controller_name)
      route = Route.new(method, path, controller, action)

      @routes.push(route)
    end

    def controller_from_string(controller_name)
      Object.const_get("#{controller_name.capitalize}Controller")
    end
  end
end

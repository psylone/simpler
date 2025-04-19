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

      @routes.find { |route| route.match?(method, path) }
    end

    def set_value_path_param(env, path)
      value = env['PATH_INFO'].match(path).post_match

      env['simpler.value_path_param'] = value
    end

    private

    def add_route(method, path, route_point)
      route_point = route_point.split('#')

      path_route, path_param = split_param_from_path(path)

      controller = controller_from_string(route_point[0])

      action = route_point[1]

      route = Route.new(method, path_route, controller, action, path_param)

      @routes.push(route)
    end

    def split_param_from_path(path)
      path_route = path.match(":")&.pre_match || path
      path_param = path.match(":")&.post_match || nil

      [path_route, path_param]
    end

    def controller_from_string(controller_name)
      Object.const_get("#{controller_name.capitalize}Controller")
    end

  end
end

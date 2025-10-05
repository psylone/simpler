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
      path = env['PATH_INFO']
      method = env['REQUEST_METHOD'].downcase.to_sym
      route = @routes.find { |route| route.match?(method, path) } # Найдем подходящий маршрут
      
      if route
        params = route.extract_params(path) # Извлекаем параметры из найденного маршрута
        env['simpler.route_params'] = params
      end
      
      route
    end

    private

    def add_route(method, path, route_point)
      route_point = route_point.split('#')
      controller = controller_from_string(route_point[0])
      action = route_point[1]
      route = Route.new(method, path, controller, action)

      @routes.push(route)
    end

    def controller_from_string(controller_name)
      Object.const_get("#{controller_name.capitalize}Controller")
    end

  end
end

module Simpler
  class Router
    class Route

      attr_reader :controller, :action, :path_param, :path

      def initialize(method, path, controller, action, path_param = nil)
        @method = method
        @path = path
        @controller = controller
        @action = action
        @path_param = path_param
      end

      def match?(method, path)
        @method == method && path.match(@path)
      end

    end
  end
end

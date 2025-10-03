require 'pry'
module Simpler
  class Router
    class Route

      attr_reader :method, :path, :controller, :action

      def initialize(method, path, controller, action)
        @method = method
        @path = path
        @controller = controller
        @action = action
      end

      def match?(method, path)
        @method == method && @path == path
        binding.pry
      end

    end
  end
end
